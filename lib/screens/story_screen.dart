import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/story_manager.dart';
import '../services/user_service.dart';
import '../models/story.dart';
import 'stage_battle_screen.dart';

/// 故事模式主界面 - 章节选择
class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('故事模式'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<StoryManager>(
        builder: (context, storyManager, _) {
          if (storyManager.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final chapters = storyManager.chapters;
          final userService = context.read<UserService>();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              return _ChapterCard(
                chapter: chapter,
                playerLevel: userService.level,
                onTap: () => _openChapter(context, chapter, userService.level),
              );
            },
          );
        },
      ),
    );
  }

  void _openChapter(BuildContext context, StoryChapter chapter, int playerLevel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChapterDetailScreen(chapter: chapter),
      ),
    );
  }
}

/// 章节卡片
class _ChapterCard extends StatelessWidget {
  final StoryChapter chapter;
  final int playerLevel;
  final VoidCallback onTap;

  const _ChapterCard({
    required this.chapter,
    required this.playerLevel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = playerLevel < chapter.requiredLevel;
    final progress = chapter.stages.where((s) => s.status == StageStatus.cleared).length;
    final total = chapter.stages.length;

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isLocked
                ? [Colors.grey.shade800, Colors.grey.shade900]
                : _getChapterColors(chapter.storySource),
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isLocked ? Colors.grey : Colors.white24,
            width: 1,
          ),
          boxShadow: isLocked ? null : [
            BoxShadow(
              color: _getChapterColors(chapter.storySource).first.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 背景装饰
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                _getChapterIcon(chapter.storySource),
                size: 150,
                color: Colors.white.withOpacity(0.05),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 章节标签
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          chapter.storySource,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isLocked) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock, size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                'Lv.${chapter.requiredLevel}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 标题
                  Text(
                    chapter.title,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey : Colors.white,
                    ),
                  ),

                  Text(
                    chapter.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 描述
                  Text(
                    chapter.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 16),

                  // 进度条
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress / total,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isLocked ? Colors.grey : Colors.amber,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$progress / $total',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getChapterColors(String source) {
    switch (source) {
      case '三国':
        return [const Color(0xFF8B4513), const Color(0xFFCD853F)]; // 棕色系
      case '水浒':
        return [const Color(0xFF228B22), const Color(0xFF90EE90)]; // 绿色系
      case '西游':
        return [const Color(0xFFFF8C00), const Color(0xFFFFD700)]; // 金色系
      case '封神':
        return [const Color(0xFF4B0082), const Color(0xFF9370DB)]; // 紫色系
      case '原创':
      default:
        return [const Color(0xFF1E3A5F), const Color(0xFF4169E1)]; // 蓝色系
    }
  }

  /// 获取章节对应的AI生成背景图路径（需提前保存PNG素材到assets）
  /// ch1_taoyuan→桃园结义, ch2_zhiqv→智取生辰纲, ch3_chibi→赤壁风云, ch4_liangshan→梁山好汉
  String? getChapterBgImage(String chapterId) => {
    'ch1_taoyuan':   'assets/story/backgrounds/taoyuan.png',
    'ch2_zhiqv':     'assets/story/backgrounds/shengchen.png',
    'ch3_chibi':     'assets/story/backgrounds/chibi.png',
    'ch4_liangshan': 'assets/story/backgrounds/liangshan.png',
  }[chapterId];

  IconData _getChapterIcon(String source) {
    switch (source) {
      case '三国':
        return Icons.account_balance;
      case '水浒':
        return Icons.terrain;
      case '西游':
        return Icons.emoji_nature;
      case '封神':
        return Icons.auto_awesome;
      case '原创':
      default:
        return Icons.auto_stories;
    }
  }
}

/// 章节详情界面 - 关卡列表
class ChapterDetailScreen extends StatelessWidget {
  final StoryChapter chapter;

  const ChapterDetailScreen({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: CustomScrollView(
        slivers: [
          // 顶部标题区域
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1A1A2E),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                chapter.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF1E3A5F),
                      const Color(0xFF1A1A2E),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getChapterIcon(chapter.storySource),
                    size: 80,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
              ),
            ),
          ),

          // 章节描述
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                chapter.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 15,
                ),
              ),
            ),
          ),

          // 关卡列表
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final stage = chapter.stages[index];
                return _StageCard(
                  stage: stage,
                  chapterSource: chapter.storySource,
                  onTap: stage.status == StageStatus.available
                      ? () => _startStage(context, stage)
                      : null,
                );
              },
              childCount: chapter.stages.length,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 30),
          ),
        ],
      ),
    );
  }

  IconData _getChapterIcon(String source) {
    switch (source) {
      case '三国': return Icons.account_balance;
      case '水浒': return Icons.terrain;
      case '西游': return Icons.emoji_nature;
      case '封神': return Icons.auto_awesome;
      default: return Icons.auto_stories;
    }
  }

  void _startStage(BuildContext context, StoryStage stage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StageBattleScreen(stage: stage),
      ),
    );
  }
}

/// 关卡卡片
class _StageCard extends StatelessWidget {
  final StoryStage stage;
  final String chapterSource;
  final VoidCallback? onTap;

  const _StageCard({
    required this.stage,
    required this.chapterSource,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = stage.status == StageStatus.locked;
    final isCleared = stage.status == StageStatus.cleared;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isLocked
              ? Colors.grey.shade900
              : isCleared
                  ? const Color(0xFF1B3A2D)
                  : const Color(0xFF252545),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCleared
                ? Colors.green.withOpacity(0.5)
                : isLocked
                    ? Colors.grey.withOpacity(0.3)
                    : const Color(0xFF4169E1).withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // 关卡编号
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isLocked
                    ? Colors.grey.withOpacity(0.3)
                    : isCleared
                        ? Colors.green.withOpacity(0.3)
                        : const Color(0xFF4169E1).withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: isLocked
                    ? const Icon(Icons.lock, color: Colors.grey)
                    : Text(
                        '${stage.stageNumber}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isCleared ? Colors.green : Colors.white,
                        ),
                      ),
              ),
            ),

            const SizedBox(width: 16),

            // 关卡信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stage.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(isLocked ? 0.4 : 0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (stage.status == StageStatus.available) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTag(Icons.shield, '推荐战力 ${stage.recommendedPower}', Colors.cyan),
                        const SizedBox(width: 8),
                        _buildTag(Icons.stars, stage.enemies.length.toString(), Colors.amber),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // 状态图标
            if (isCleared)
              const Icon(Icons.check_circle, color: Colors.green, size: 30)
            else if (!isLocked)
              const Icon(Icons.play_circle_outline, color: Colors.white54, size: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }
}
