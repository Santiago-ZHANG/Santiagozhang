import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/lan_multiplayer.dart';
import '../providers/user_provider.dart';
import 'battle_screen.dart';

/// 局域网联机大厅
class LANLobbyScreen extends StatefulWidget {
  const LANLobbyScreen({super.key});

  @override
  State<LANLobbyScreen> createState() => _LANLobbyScreenState();
}

class _LANLobbyScreenState extends State<LANLobbyScreen> {
  final LANMultiplayerService _lanService = LANMultiplayerService();
  final List<DiscoveredPlayer> _players = [];
  StreamSubscription? _sub;
  bool _isSearching = false;
  bool _isHosting = false;
  String? _connectedPlayer;
  DiscoveredPlayer? _selectedHost;

  @override
  void initState() {
    super.initState();
    _sub = _lanService.events.listen(_handleEvent);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _lanService.dispose();
    super.dispose();
  }

  void _handleEvent(LANEvent event) {
    if (!mounted) return;
    switch (event.type) {
      case LANEventType.playerDiscovered:
        final data = event.data;
        final player = DiscoveredPlayer(
          name: data['name'] ?? '未知',
          playerId: data['playerId'] ?? '',
          address: data['address'] ?? '0.0.0.0',
          role: data['role'] == 'host' ? PlayerRole.host : PlayerRole.peer,
        );
        if (!_players.any((p) => p.playerId == player.playerId)) {
          setState(() => _players.add(player));
        }
        break;

      case LANEventType.connected:
        setState(() => _connectedPlayer = event.data['host'] ?? '对手');
        _showMatchFoundDialog();
        break;

      case LANEventType.disconnected:
        setState(() => _connectedPlayer = null);
        _showSnackBar('对手已断开', Colors.orange);
        break;

      case LANEventType.error:
        _showSnackBar(event.data['message'] ?? '连接错误', Colors.red);
        break;

      default:
        break;
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _startHost() async {
    final user = Provider.of<UserProvider>(context, listen: false);
    setState(() => _isHosting = true);
    _showSnackBar('正在创建房间...', Colors.blue);
    await _lanService.startHosting(user.playerName, user.playerId);
    _showSnackBar('房间已创建，等待对手加入...', Colors.green);
  }

  Future<void> _startSearch() async {
    setState(() {
      _isSearching = true;
      _players.clear();
    });
    _showSnackBar('正在搜索附近玩家...', Colors.blue);
    await _lanService.startDiscovery();
  }

  Future<void> _stopSearch() async {
    _lanService.stopDiscovery();
    setState(() => _isSearching = false);
  }

  Future<void> _joinAsPlayer(DiscoveredPlayer host) async {
    setState(() => _selectedHost = host);
    _lanService.stopDiscovery();
    _showSnackBar('正在连接 ${host.name}...', Colors.blue);
    await _lanService.connectTo(host);
  }

  void _showMatchFoundDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Row(
          children: [
            Icon(Icons.handshake, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('对战就绪!', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          '与 $_connectedPlayer 建立连接！',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startBattle();
            },
            child: const Text('开始对战', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _startBattle() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const BattleScreen(playerDeck: []),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text(
          '🌐 局域网对战',
          style: TextStyle(color: Colors.white, letterSpacing: 2),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _lanService.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 状态卡片
            _buildStatusCard(),

            const SizedBox(height: 24),

            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.wifi,
                    label: _isHosting ? '房间已创建' : '创建房间',
                    color: Colors.green,
                    isActive: _isHosting,
                    onTap: _isHosting ? null : _startHost,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.search,
                    label: _isSearching ? '搜索中...' : '搜索玩家',
                    color: Colors.blue,
                    isActive: _isSearching,
                    onTap: _isSearching ? _stopSearch : _startSearch,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 玩家列表
            if (_players.isNotEmpty) ...[
              const Row(
                children: [
                  Icon(Icons.people, color: Colors.white54, size: 18),
                  SizedBox(width: 8),
                  Text(
                    '发现的玩家',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _players.length,
                  itemBuilder: (ctx, i) => _buildPlayerTile(_players[i]),
                ),
              ),
            ] else if (_isSearching) ...[
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFFD4AF37)),
                      SizedBox(height: 16),
                      Text(
                        '搜索中...',
                        style: TextStyle(color: Colors.white54),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '确保对手在同一个WiFi下',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              )
            ] else if (_isHosting) ...[
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.home,
                        color: Color(0xFFD4AF37),
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '房间已创建',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '等待对手加入...',
                        style: TextStyle(color: Colors.white.withAlpha(150)),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '让对手搜索房间',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              )
            ] else ...[
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white24, size: 64),
                      SizedBox(height: 16),
                      Text(
                        '暂未搜索',
                        style: TextStyle(color: Colors.white38),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '点击「搜索玩家」查找局域网内的对手',
                        style: TextStyle(color: Colors.white24, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final user = Provider.of<UserProvider>(context, listen: false);
    final status = _isHosting
        ? '🟢 作为主机运行'
        : _isSearching
            ? '🔵 搜索中'
            : _connectedPlayer != null
                ? '🟡 已连接: $_connectedPlayer'
                : '⚪ 待机';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withAlpha(50),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: Color(0xFF6C63FF), size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.playerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${user.playerId.substring(0, 8)}...',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isActive,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isActive ? color.withAlpha(50) : color.withAlpha(30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? color : color.withAlpha(100),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isActive)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerTile(DiscoveredPlayer player) {
    final isHost = player.role == PlayerRole.host;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHost ? const Color(0xFFD4AF37).withAlpha(100) : Colors.white10,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: (isHost ? const Color(0xFFD4AF37) : Colors.blue).withAlpha(50),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isHost ? Icons.home : Icons.person,
            color: isHost ? const Color(0xFFD4AF37) : Colors.blue,
          ),
        ),
        title: Text(
          player.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          isHost ? '🏠 房间主机' : '👤 玩家',
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
        trailing: isHost
            ? const Icon(Icons.chevron_right, color: Colors.white54)
            : const Icon(Icons.link, color: Colors.blue),
        onTap: isHost ? () => _joinAsPlayer(player) : null,
      ),
    );
  }
}
