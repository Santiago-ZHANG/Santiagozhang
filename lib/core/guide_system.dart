import 'package:flutter/material.dart';

/// 新手引导步骤
class GuideStep {
  final String title;
  final String description;
  final String? imageEmoji; // 替代图片的 emoji
  final String? targetWidget; // 高亮目标 widget key
  final Alignment tooltipAlignment; // 提示框位置
  final bool isFullScreen; // 是否全屏（无高亮）

  const GuideStep({
    required this.title,
    required this.description,
    this.imageEmoji,
    this.targetWidget,
    this.tooltipAlignment = Alignment.topCenter,
    this.isFullScreen = false,
  });
}

/// 新手引导管理器
class GuideManager {
  static const List<List<GuideStep>> _guides = [
    // 主界面引导
    [
      GuideStep(
        title: '⚔️ 欢迎来到卡灵战境',
        description:
            '这是一款 AI + AR 集换式卡牌对战游戏。\n\n'
                '用龙珠扫描仪扫描真实物品，AI 将为你生成独一无二的卡牌！',
        imageEmoji: '🎴',
        isFullScreen: true,
        tooltipAlignment: Alignment.center,
      ),
      GuideStep(
        title: '📸 龙珠扫描仪',
        description:
            '点击首页的「扫描仪」按钮，\n用相机扫描真实物品，\nAI 将分析特征并生成专属卡牌！',
        imageEmoji: '📸',
        isFullScreen: false,
        tooltipAlignment: Alignment.bottomCenter,
      ),
      GuideStep(
        title: '🃏 卡牌收藏',
        description:
            '你生成的所有卡牌都保存在收藏中。\n点击卡牌可以查看详细属性和技能。\n卡牌稀有度：N → R → SR → SSR → UR',
        imageEmoji: '🃏',
        isFullScreen: false,
        tooltipAlignment: Alignment.topCenter,
      ),
      GuideStep(
        title: '⚔️ 对战',
        description:
            '组建你的卡组，与敌方 AI 展开对战！\n\n'
                '• 选择手牌 → 选择线路 → 点击「出牌」\n'
                '• 消灭对方卡牌可占领线路\n'
                '• 占领 2 条线路即获胜！',
        imageEmoji: '⚔️',
        isFullScreen: true,
        tooltipAlignment: Alignment.center,
      ),
      GuideStep(
        title: '💡 战斗技巧',
        description:
            '• 高速单位优先攻击\n'
                '• 防御型单位放在前排抗伤\n'
                '• 注意敌方卡牌的元素属性\n'
                '• 占领线路后再进攻更稳！',
        imageEmoji: '💡',
        isFullScreen: true,
        tooltipAlignment: Alignment.center,
      ),
      GuideStep(
        title: '🏆 成就系统',
        description:
            '在个人中心查看成就进度。\n'
                '完成成就可获得金币和称号奖励！',
        imageEmoji: '🏆',
        isFullScreen: false,
        tooltipAlignment: Alignment.topCenter,
      ),
      GuideStep(
        title: '🚀 开始冒险！',
        description:
            '你已经掌握了基础！\n\n'
                '现在去「扫描仪」扫描你的第一张卡牌，\n'
                '然后来一场对战吧！',
        imageEmoji: '🚀',
        isFullScreen: true,
        tooltipAlignment: Alignment.center,
      ),
    ],
  ];

  static bool _completed = false;
  static int _currentGuideIndex = 0;
  static int _currentStepIndex = 0;

  /// 是否已完成新手引导
  static bool get isCompleted => _completed;

  /// 开始/继续引导
  static void start({int guideIndex = 0}) {
    if (_completed) return;
    _currentGuideIndex = guideIndex;
    _currentStepIndex = 0;
  }

  /// 获取当前步骤
  static GuideStep? get currentStep {
    if (_completed) return null;
    final guides = _guides[_currentGuideIndex];
    if (_currentStepIndex >= guides.length) return null;
    return guides[_currentStepIndex];
  }

  /// 总步骤数
  static int get totalSteps => _guides[_currentGuideIndex].length;

  /// 当前步骤编号（从1开始）
  static int get currentStepNumber => _currentStepIndex + 1;

  /// 进入下一步
  static bool next() {
    final guides = _guides[_currentGuideIndex];
    if (_currentStepIndex < guides.length - 1) {
      _currentStepIndex++;
      return true;
    }
    return false;
  }

  /// 完成引导
  static void complete() {
    _completed = true;
    _currentStepIndex = 0;
    _currentGuideIndex = 0;
  }

  /// 重置引导（用于测试）
  static void reset() {
    _completed = false;
    _currentStepIndex = 0;
    _currentGuideIndex = 0;
  }

  /// 显示引导弹窗
  static void showGuideDialog(BuildContext context) {
    if (_completed) return;
    start();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _GuideDialog(
        onNext: () {
          if (!next()) {
            complete();
            Navigator.pop(ctx);
          }
        },
        onSkip: () {
          complete();
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

/// 引导弹窗组件
class _GuideDialog extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _GuideDialog({
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final step = GuideManager.currentStep;
    if (step == null) return const SizedBox.shrink();

    final stepNum = GuideManager.currentStepNumber;
    final total = GuideManager.totalSteps;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6C63FF).withOpacity(0.2),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 步骤指示器
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(total, (i) {
                return Container(
                  width: i == stepNum - 1 ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i < stepNum
                        ? const Color(0xFF6C63FF)
                        : Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              '第 $stepNum / $total 步',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
            const SizedBox(height: 20),

            // Emoji 大图
            if (step.imageEmoji != null)
              Text(
                step.imageEmoji!,
                style: const TextStyle(fontSize: 56),
              ),
            const SizedBox(height: 16),

            // 标题
            Text(
              step.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // 描述
            Text(
              step.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // 按钮行
            Row(
              children: [
                TextButton(
                  onPressed: onSkip,
                  child: const Text(
                    '跳过',
                    style: TextStyle(color: Colors.white38),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                    stepNum == total ? '开始冒险！🚀' : '下一步 →',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 新手引导覆盖层（可选使用 Overlay）
class GuideOverlay {
  static OverlayEntry? _currentOverlay;

  static void show(BuildContext context) {
    if (GuideManager.isCompleted) return;
    GuideManager.start();

    _currentOverlay = OverlayEntry(
      builder: (ctx) => _GuideOverlayWidget(
        onDismiss: hide,
      ),
    );

    Overlay.of(context).insert(_currentOverlay!);
  }

  static void hide() {
    _currentOverlay?.remove();
    _currentOverlay = null;
  }

  static void update() {
    _currentOverlay?.markNeedsBuild();
  }
}

class _GuideOverlayWidget extends StatelessWidget {
  final VoidCallback onDismiss;

  const _GuideOverlayWidget({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final step = GuideManager.currentStep;
    if (step == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onDismiss());
      return const SizedBox.shrink();
    }

    final stepNum = GuideManager.currentStepNumber;
    final total = GuideManager.totalSteps;

    return Material(
      color: Colors.black54,
      child: Stack(
        children: [
          // 跳过按钮
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: TextButton(
              onPressed: () {
                GuideManager.complete();
                onDismiss();
              },
              child: const Text(
                '跳过引导 ✕',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          ),
          // 引导内容
          Center(
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF6C63FF)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (step.imageEmoji != null)
                    Text(step.imageEmoji!, style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    step.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(total, (i) {
                      return Container(
                        width: i == stepNum - 1 ? 16 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i < stepNum
                              ? const Color(0xFF6C63FF)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (!GuideManager.next()) {
                        GuideManager.complete();
                        onDismiss();
                      } else {
                        GuideManager.update();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      minimumSize: const Size(160, 40),
                    ),
                    child: Text(
                      stepNum == total ? '开始冒险！🚀' : '下一步 →',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
