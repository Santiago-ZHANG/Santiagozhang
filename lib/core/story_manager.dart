import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card.dart';
import '../models/story.dart';
import 'story_data.dart';

/// 故事进度管理器
class StoryManager extends ChangeNotifier {
  static const String _progressKey = 'card_realm_story_progress';
  static const String _stageKey = 'card_realm_stage_progress_';

  List<StoryChapter> _chapters = [];
  Map<String, List<StageStatus>> _stageProgress = {};
  bool _isLoading = true;

  List<StoryChapter> get chapters => List.unmodifiable(_chapters);
  bool get isLoading => _isLoading;

  StoryManager() {
    _loadProgress();
  }

  /// 加载存档
  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 加载章节解锁状态
      final progressJson = prefs.getString(_progressKey);
      if (progressJson != null) {
        final decoded = jsonDecode(progressJson) as Map<String, dynamic>;
        _stageProgress = {
          for (final entry in decoded.entries)
            entry.key: (entry.value as List)
                .map((e) => StageStatus.values[e as int])
                .toList(),
        };
      }

      // 初始化章节数据并应用存档
      _chapters = StoryData.getAllChapters();
      _applyProgress();

    } catch (e) {
      debugPrint('Error loading story progress: $e');
      _chapters = StoryData.getAllChapters();
      _initDefaultProgress();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 初始化默认进度
  void _initDefaultProgress() {
    for (var chapter in _chapters) {
      _stageProgress[chapter.id] = List.filled(chapter.stages.length, StageStatus.locked);
      // 第一章第一关设为可用
      if (chapter.stages.isNotEmpty) {
        _stageProgress[chapter.id]![0] = StageStatus.available;
      }
    }
  }

  /// 应用存档进度到章节数据
  void _applyProgress() {
    for (var chapter in _chapters) {
      final saved = _stageProgress[chapter.id];
      if (saved != null && saved.length == chapter.stages.length) {
        for (int i = 0; i < chapter.stages.length; i++) {
          chapter.stages[i].status = saved[i];
        }
      } else {
        // 没有存档，初始化
        _stageProgress[chapter.id] = List.filled(chapter.stages.length, StageStatus.locked);
        if (chapter.stages.isNotEmpty) {
          chapter.stages[0].status = StageStatus.available;
          _stageProgress[chapter.id]![0] = StageStatus.available;
        }
      }
    }
  }

  /// 保存进度
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _stageProgress.map((key, value) =>
        MapEntry(key, value.map((e) => e.index).toList()));
      await prefs.setString(_progressKey, jsonEncode(encoded));
    } catch (e) {
      debugPrint('Error saving story progress: $e');
    }
  }

  /// 获取章节状态
  ChapterStatus getChapterStatus(StoryChapter chapter) {
    int clearedCount = 0;
    for (var stage in chapter.stages) {
      if (stage.status == StageStatus.cleared) clearedCount++;
    }

    if (clearedCount == chapter.stages.length) return ChapterStatus.cleared;
    if (chapter.stages.first.status == StageStatus.available) return ChapterStatus.available;
    return ChapterStatus.locked;
  }

  /// 检查章节是否可挑战（等级限制）
  bool canChallengeChapter(StoryChapter chapter, int playerLevel) {
    return playerLevel >= chapter.requiredLevel;
  }

  /// 挑战关卡（开始战斗）
  bool startStage(String stageId) {
    for (var chapter in _chapters) {
      for (var stage in chapter.stages) {
        if (stage.id == stageId && stage.status == StageStatus.available) {
          return true;
        }
      }
    }
    return false;
  }

  /// 通关关卡
  Future<StageRewards?> clearStage(String stageId) async {
    for (var chapter in _chapters) {
      for (int i = 0; i < chapter.stages.length; i++) {
        if (chapter.stages[i].id == stageId) {
          // 更新状态
          chapter.stages[i].status = StageStatus.cleared;
          _stageProgress[chapter.id]![i] = StageStatus.cleared;

          // 解锁下一关
          if (i + 1 < chapter.stages.length) {
            if (chapter.stages[i + 1].status == StageStatus.locked) {
              chapter.stages[i + 1].status = StageStatus.available;
              _stageProgress[chapter.id]![i + 1] = StageStatus.available;
            }
          }

          // 如果是章节最后一关，解锁下一章第一关
          if (i == chapter.stages.length - 1) {
            _unlockNextChapter(chapter);
          }

          await _saveProgress();
          notifyListeners();

          return chapter.stages[i].rewards;
        }
      }
    }
    return null;
  }

  /// 解锁下一章节
  void _unlockNextChapter(StoryChapter completedChapter) {
    int chapterIndex = _chapters.indexOf(completedChapter);
    if (chapterIndex + 1 < _chapters.length) {
      var nextChapter = _chapters[chapterIndex + 1];
      if (nextChapter.stages.isNotEmpty) {
        if (nextChapter.stages[0].status == StageStatus.locked) {
          nextChapter.stages[0].status = StageStatus.available;
          _stageProgress[nextChapter.id]![0] = StageStatus.available;
        }
      }
    }
  }

  /// 获取当前章节进度
  Map<String, int> getChapterProgress(StoryChapter chapter) {
    int total = chapter.stages.length;
    int cleared = chapter.stages.where((s) => s.status == StageStatus.cleared).length;
    return {'total': total, 'cleared': cleared};
  }

  /// 获取总体完成度
  double get totalProgress {
    int total = 0;
    int cleared = 0;
    for (var chapter in _chapters) {
      for (var stage in chapter.stages) {
        total++;
        if (stage.status == StageStatus.cleared) cleared++;
      }
    }
    return total > 0 ? cleared / total : 0;
  }

  /// 重置所有进度
  Future<void> resetProgress() async {
    _stageProgress.clear();
    _initDefaultProgress();
    for (var chapter in _chapters) {
      for (int i = 0; i < chapter.stages.length; i++) {
        chapter.stages[i].status = _stageProgress[chapter.id]![i];
      }
    }
    await _saveProgress();
    notifyListeners();
  }

  /// 检查指定关卡
  StoryStage? getStage(String stageId) {
    for (var chapter in _chapters) {
      for (var stage in chapter.stages) {
        if (stage.id == stageId) return stage;
      }
    }
    return null;
  }

  /// 获取关卡所属章节
  StoryChapter? getChapterForStage(String stageId) {
    for (var chapter in _chapters) {
      for (var stage in chapter.stages) {
        if (stage.id == stageId) return chapter;
      }
    }
    return null;
  }
}
