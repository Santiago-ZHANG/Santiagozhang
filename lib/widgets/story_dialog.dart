import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 故事对话组件
/// 显示角色头像 + 对话文字
class StoryDialog extends StatefulWidget {
  final List<StoryDialogItem> dialogs;
  final int currentIndex;
  final VoidCallback onNext;
  final VoidCallback? onComplete;

  const StoryDialog({
    super.key,
    required this.dialogs,
    required this.currentIndex,
    required this.onNext,
    this.onComplete,
  });

  @override
  State<StoryDialog> createState() => _StoryDialogState();
}

class _StoryDialogState extends State<StoryDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  String _displayedText = '';
  int _charIndex = 0;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    );
    _startTyping();
  }

  @override
  void didUpdateWidget(StoryDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _charIndex = 0;
      _displayedText = '';
      _startTyping();
    }
  }

  void _startTyping() {
    if (widget.currentIndex >= widget.dialogs.length) return;

    final fullText = widget.dialogs[widget.currentIndex].text;
    _isTyping = true;
    _typeNextChar(fullText);
  }

  void _typeNextChar(String fullText) async {
    if (_charIndex < fullText.length) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() {
          _displayedText = fullText.substring(0, _charIndex + 1);
          _charIndex++;
        });
        _typeNextChar(fullText);
      }
    } else {
      _isTyping = false;
    }
  }

  void _skipToEnd() {
    if (widget.currentIndex < widget.dialogs.length) {
      setState(() {
        _displayedText = widget.dialogs[widget.currentIndex].text;
        _charIndex = widget.dialogs[widget.currentIndex].text.length;
        _isTyping = false;
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentIndex >= widget.dialogs.length) {
      return const SizedBox.shrink();
    }

    final current = widget.dialogs[widget.currentIndex];
    final isLast = widget.currentIndex == widget.dialogs.length - 1;

    return GestureDetector(
      onTap: () {
        if (_isTyping) {
          _skipToEnd();
        } else {
          if (isLast) {
            widget.onComplete?.call();
          } else {
            widget.onNext();
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // 对话框
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: current.speakerColor.withOpacity(0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: current.speakerColor.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 说话者名字 + 头像圆
                    Row(
                      children: [
                        // 角色头像圆
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: current.speakerColor.withOpacity(0.3),
                            border: Border.all(color: current.speakerColor, width: 2),
                            boxShadow: [
                              BoxShadow(color: current.speakerColor.withOpacity(0.4), blurRadius: 8),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              current.speakerName.isNotEmpty
                                  ? current.speakerName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: current.speakerColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: current.speakerColor.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            current.speakerName,
                            style: TextStyle(
                              color: current.speakerColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 对话文字
                    Text(
                      _displayedText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // 继续提示
                    Align(
                      alignment: Alignment.bottomRight,
                      child: AnimatedOpacity(
                        opacity: _isTyping ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLast ? '点击结束' : '点击继续',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              isLast ? Icons.check_circle : Icons.arrow_forward_ios,
                              color: Colors.white.withOpacity(0.5),
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 对话数据项
class StoryDialogItem {
  final String speakerName;
  final String speakerId; // 用于查找头像资源
  final Color speakerColor;
  final String text;

  const StoryDialogItem({
    required this.speakerName,
    required this.speakerId,
    required this.speakerColor,
    required this.text,
  });
}

/// 对话头像组件
class DialogAvatar extends StatelessWidget {
  final String speakerId;
  final Color borderColor;
  final double size;

  const DialogAvatar({
    super.key,
    required this.speakerId,
    required this.borderColor,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    // 从assets加载头像
    final avatarPath = _getAvatarPath(speakerId);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.5),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: avatarPath != null
            ? Image.asset(
                avatarPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
              )
            : _buildDefaultAvatar(),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: borderColor.withOpacity(0.3),
      child: Icon(
        Icons.person,
        color: borderColor,
        size: size * 0.5,
      ),
    );
  }

  String? _getAvatarPath(String speakerId) {
    // AI 生成的 PNG 插画（需提前保存到 assets/story/characters/）
    final paths = {
      'liubei': 'assets/story/characters/liubei.png',
      'guanyu': 'assets/story/characters/guanyu.png',
      'zhangfei': 'assets/story/characters/zhangfei.png',
      'zhugeliang': 'assets/story/characters/zhugeliang.png',
      'caocao': 'assets/story/characters/caocao.png',
      'songjiang': 'assets/story/characters/songjiang.png',
      'wusong': 'assets/story/characters/wusong.png',
      'linchong': 'assets/story/characters/linchong.png',
    };
    return paths[speakerId];
  }
}

/// 角色颜色定义
class CharacterColors {
  static const Color liubei = Color(0xFF228b22);   // 绿色
  static const Color guanyu = Color(0xFF228b22);   // 绿色
  static const Color zhangfei = Color(0xFF4169e1); // 蓝色
  static const Color zhugeliang = Color(0xFF9370db); // 紫色
  static const Color caocao = Color(0xFF9370db);    // 紫色
  static const Color songjiang = Color(0xFF4169e1); // 蓝色
  static const Color wusong = Color(0xFFff6347);    // 红色
  static const Color linchong = Color(0xFF228b22); // 绿色

  static Color getColor(String speakerId) {
    return {
          'liubei': liubei,
          'guanyu': guanyu,
          'zhangfei': zhangfei,
          'zhugeliang': zhugeliang,
          'caocao': caocao,
          'songjiang': songjiang,
          'wusong': wusong,
          'linchong': linchong,
        }[speakerId] ??
        Colors.grey;
  }
}
