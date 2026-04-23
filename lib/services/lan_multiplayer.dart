import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// 局域网联机服务
/// 使用 UDP 广播发现 + TCP 传输游戏数据
class LANMultiplayerService {
  static const int discoveryPort = 45678;
  static const int gamePort = 45679;

  RawDatagramSocket? _udpSocket;
  ServerSocket? _tcpServer;
  Socket? _tcpClient;

  final _discoveredPlayers = <DiscoveredPlayer>{};
  final _gameEvents = StreamController<LANEvent>.broadcast();
  Timer? _discoveryTimer;

  Stream<LANEvent> get events => _gameEvents.stream;
  Set<DiscoveredPlayer> get discoveredPlayers => Set.from(_discoveredPlayers);
  bool get isHosting => _tcpServer != null;
  bool get isConnected => _tcpClient != null;

  /// 开始广播自己（作为主机）
  Future<void> startHosting(String playerName, String playerId) async {
    await _startUDPBroadcast(playerName, playerId);
    _tcpServer = await ServerSocket.bind(InternetAddress.anyIPv4, gamePort);
    _tcpServer!.listen(_onIncomingConnection);
    _gameEvents.add(LANEvent(
      type: LANEventType.hostingStarted,
      data: {'playerName': playerName},
    ));
  }

  /// 停止联机
  Future<void> stop() async {
    _discoveryTimer?.cancel();
    _udpSocket?.close();
    _tcpServer?.close();
    _tcpClient?.close();
    _udpSocket = null;
    _tcpServer = null;
    _tcpClient = null;
    _discoveredPlayers.clear();
  }

  /// 开始搜索其他玩家
  Future<void> startDiscovery() async {
    try {
      _udpSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
        reuseAddress: true,
        reusePort: true,
      );
      _udpSocket!.broadcastEnabled = true;

      _udpSocket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _udpSocket!.receive();
          if (datagram != null) {
            _handleDiscoveryPacket(datagram);
          }
        }
      });

      // 定期发送搜索广播
      _sendDiscoveryBroadcast('SEARCH');
      _discoveryTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        _sendDiscoveryBroadcast('SEARCH');
      });
    } catch (e) {
      _gameEvents.add(LANEvent(
        type: LANEventType.error,
        data: {'message': '启动发现失败: $e'},
      ));
    }
  }

  /// 停止搜索
  void stopDiscovery() {
    _discoveryTimer?.cancel();
    _udpSocket?.close();
    _udpSocket = null;
    _discoveredPlayers.clear();
  }

  /// 连接到主机
  Future<void> connectTo(DiscoveredPlayer host) async {
    try {
      final internetAddress = InternetAddress(host.address);
      _tcpClient = await Socket.connect(internetAddress, gamePort,
        timeout: const Duration(seconds: 5),
      );
      _tcpClient!.listen(
        (data) => _onGameData(data),
        onError: (e) => _gameEvents.add(LANEvent(
          type: LANEventType.error,
          data: {'message': '连接错误: $e'},
        )),
        onDone: () => _gameEvents.add(const LANEvent(
          type: LANEventType.disconnected,
        )),
      );

      // 发送握手
      _sendTCPMessage({'type': 'HELLO', 'playerId': host.playerId});

      _gameEvents.add(LANEvent(
        type: LANEventType.connected,
        data: {'host': host.name},
      ));
    } catch (e) {
      _gameEvents.add(LANEvent(
        type: LANEventType.error,
        data: {'message': '连接失败: $e'},
      ));
    }
  }

  /// 发送游戏动作
  Future<void> sendGameAction(Map<String, dynamic> action) async {
    if (_tcpClient == null) return;
    _sendTCPMessage({
      'type': 'ACTION',
      'action': action,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// 发送聊天消息
  Future<void> sendChat(String message) async {
    _sendTCPMessage({'type': 'CHAT', 'message': message});
  }

  void _sendDiscoveryBroadcast(String msg) {
    if (_udpSocket == null) return;
    // 发送到本地网络的广播地址
    try {
      _udpSocket!.send(
        utf8.encode(msg),
        InternetAddress('255.255.255.255'),
        discoveryPort,
      );
    } catch (_) {}
  }

  Future<void> _startUDPBroadcast(String playerName, String playerId) async {
    try {
      _udpSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
        reuseAddress: true,
      );
      _udpSocket!.broadcastEnabled = true;

      _udpSocket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _udpSocket!.receive();
          if (datagram != null) {
            _handleDiscoveryPacket(datagram);
          }
        }
      });

      // 定期广播自己
      _discoveryTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        _broadcastPresence(playerName, playerId, 'HOST');
      });
    } catch (e) {
      _gameEvents.add(LANEvent(
        type: LANEventType.error,
        data: {'message': '广播失败: $e'},
      ));
    }
  }

  void _broadcastPresence(String playerName, String playerId, String role) {
    if (_udpSocket == null) return;
    final msg = jsonEncode({
      'name': playerName,
      'playerId': playerId,
      'role': role, // HOST or PEER
      'port': gamePort,
    });
    try {
      _udpSocket!.send(
        utf8.encode(msg),
        InternetAddress('255.255.255.255'),
        discoveryPort,
      );
    } catch (_) {}
  }

  void _handleDiscoveryPacket(Datagram datagram) {
    try {
      final data = jsonDecode(utf8.decode(datagram.data));
      final name = data['name'] as String?;
      final playerId = data['playerId'] as String?;
      final role = data['role'] as String?;

      if (name == null || playerId == null || role == null) return;

      final player = DiscoveredPlayer(
        name: name,
        playerId: playerId,
        address: datagram.address.address,
        role: role == 'HOST' ? PlayerRole.host : PlayerRole.peer,
      );

      _discoveredPlayers.add(player);
      _gameEvents.add(LANEvent(
        type: LANEventType.playerDiscovered,
        data: player.toJson(),
      ));
    } catch (_) {}
  }

  void _onIncomingConnection(Socket socket) {
    socket.listen(
      (data) => _onGameData(data),
      onError: (e) => _gameEvents.add(LANEvent(
        type: LANEventType.error,
        data: {'message': '连接错误: $e'},
      )),
      onDone: () => _gameEvents.add(const LANEvent(
        type: LANEventType.disconnected,
      )),
    );

    _gameEvents.add(LANEvent(
      type: LANEventType.playerJoined,
      data: {'address': socket.remoteAddress.address},
    ));
  }

  void _onGameData(List<int> data) {
    try {
      final msg = jsonDecode(utf8.decode(data));
      final type = msg['type'] as String?;

      switch (type) {
        case 'HELLO':
          _gameEvents.add(LANEvent(
            type: LANEventType.connected,
            data: {'playerId': msg['playerId']},
          ));
          break;
        case 'ACTION':
          _gameEvents.add(LANEvent(
            type: LANEventType.gameAction,
            data: msg['action'] as Map<String, dynamic>,
          ));
          break;
        case 'CHAT':
          _gameEvents.add(LANEvent(
            type: LANEventType.chatMessage,
            data: {'message': msg['message']},
          ));
          break;
        case 'SYNC':
          _gameEvents.add(LANEvent(
            type: LANEventType.stateSync,
            data: msg['state'] as Map<String, dynamic>,
          ));
          break;
      }
    } catch (_) {}
  }

  void _sendTCPMessage(Map<String, dynamic> msg) {
    if (_tcpClient == null) return;
    try {
      _tcpClient!.write('${jsonEncode(msg)}\n');
    } catch (_) {}
  }

  /// 作为主机发送状态同步
  void sendStateSync(Map<String, dynamic> state) {
    _sendTCPMessage({'type': 'SYNC', 'state': state});
  }

  void dispose() {
    stop();
    _gameEvents.close();
  }
}

/// 发现的玩家
class DiscoveredPlayer {
  final String name;
  final String playerId;
  final String address; // IP字符串
  final PlayerRole role;

  DiscoveredPlayer({
    required this.name,
    required this.playerId,
    required this.address,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'playerId': playerId,
    'address': address,
    'role': role.name,
  };
}

enum PlayerRole { host, peer }

/// LAN 事件类型
enum LANEventType {
  hostingStarted,
  playerDiscovered,
  playerJoined,
  playerLeft,
  connected,
  disconnected,
  gameAction,
  stateSync,
  chatMessage,
  error,
}

/// LAN 事件
class LANEvent {
  final LANEventType type;
  final Map<String, dynamic> data;

  const LANEvent({required this.type, this.data = const {}});
}
