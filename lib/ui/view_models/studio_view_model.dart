import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/services/gemini_service.dart';
import '../../data/services/local_storage_service.dart';
import '../../data/services/notification_service.dart';
import '../../domain/models/app_models.dart';

class StudioViewModel extends ChangeNotifier {
  StudioViewModel({
    required LocalStorageService storage,
    required GeminiService gemini,
  }) : this._internal(storage, gemini);

  StudioViewModel._internal(this._storage, this._gemini);

  static const _uuid = Uuid();

  final LocalStorageService _storage;
  final GeminiService _gemini;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isGeneratingBatch = false;
  bool get isGeneratingBatch => _isGeneratingBatch;

  String _generationStatus = '';
  String get generationStatus => _generationStatus;

  String? _generatingIllustrationPostId;
  String? get generatingIllustrationPostId => _generatingIllustrationPostId;

  String? _generatingFigurePostId;
  String? get generatingFigurePostId => _generatingFigurePostId;

  String? _refiningPostId;
  String? get refiningPostId => _refiningPostId;

  List<TopicBatch> _topics = [];
  List<TopicBatch> get topics => List.unmodifiable(_topics);

  List<ThreadPost> _posts = [];
  List<ThreadPost> get posts => List.unmodifiable(_posts);

  StudioSettings _settings = const StudioSettings();
  StudioSettings get settings => _settings;

  List<ThreadPost> get pendingReviewPosts =>
      _posts.where((p) => p.status == PostStatus.pendingReview).toList()
        ..sort((a, b) {
          final dateCmp = b.createdAt.compareTo(a.createdAt);
          if (dateCmp != 0) return dateCmp;
          return a.batchIndex.compareTo(b.batchIndex);
        });

  List<ThreadPost> get scheduledPosts => _posts
      .where(
        (p) => p.status == PostStatus.scheduled || p.status == PostStatus.paused,
      )
      .toList()
    ..sort((a, b) {
      final at = a.scheduledAt ?? DateTime(2100);
      final bt = b.scheduledAt ?? DateTime(2100);
      return at.compareTo(bt);
    });

  List<ThreadPost> get activeScheduledPosts => scheduledPosts
      .where((p) => p.status == PostStatus.scheduled && p.scheduledAt != null)
      .toList();

  List<ThreadPost> get publishedPosts =>
      _posts.where((p) => p.status == PostStatus.published).toList()
        ..sort((a, b) {
          final at = a.publishedAt ?? a.createdAt;
          final bt = b.publishedAt ?? b.createdAt;
          return bt.compareTo(at);
        });

  ThreadPost? get nextUpcomingPost {
    final active = activeScheduledPosts;
    if (active.isEmpty) return null;
    return active.first;
  }

  int get coverageDays => activeScheduledPosts.length * _settings.intervalDays;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final loaded = await _storage.loadAll();
    _topics = loaded.topics;
    _posts = loaded.posts;
    _settings = loaded.settings;

    _isLoading = false;
    notifyListeners();

    await NotificationService.instance.syncScheduledPosts(_posts, _settings);
  }

  ThreadPost? findPostById(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  DateTime computeNextAvailableSlot() {
    final now = DateTime.now();
    final active = activeScheduledPosts;

    if (active.isEmpty) {
      final lastPublished = publishedPosts.isNotEmpty
          ? publishedPosts.first.publishedAt
          : null;
      if (lastPublished != null) {
        final candidate = DateTime(
          lastPublished.year,
          lastPublished.month,
          lastPublished.day,
          _settings.scheduleHour,
          _settings.scheduleMinute,
        ).add(Duration(days: _settings.intervalDays));
        if (candidate.isAfter(now)) return candidate;
      }
      final todaySlot = DateTime(
        now.year,
        now.month,
        now.day,
        _settings.scheduleHour,
        _settings.scheduleMinute,
      );
      return todaySlot.isAfter(now.add(const Duration(minutes: 10)))
          ? todaySlot
          : todaySlot.add(const Duration(days: 1));
    }

    final latest = active.last.scheduledAt!;
    return DateTime(
      latest.year,
      latest.month,
      latest.day,
      _settings.scheduleHour,
      _settings.scheduleMinute,
    ).add(Duration(days: _settings.intervalDays));
  }

  Future<int> generateTopicBatch({
    required String title,
    required String category,
    int count = 10,
  }) async {
    _isGeneratingBatch = true;
    _generationStatus = 'AI đang tra cứu y văn & biên soạn $count bài...';
    notifyListeners();

    try {
      final topicId = _uuid.v4();
      final generatedPosts = await _gemini.generateTopicBatch(
        topicId: topicId,
        topicTitle: title.trim(),
        category: category,
        settings: _settings,
        count: count,
      );

      final batch = TopicBatch(
        id: topicId,
        title: title.trim(),
        category: category,
        createdAt: DateTime.now(),
      );

      _topics = [batch, ..._topics];
      _posts = [...generatedPosts, ..._posts];
      await _persistAll();

      // Optionally generate AI illustrations for the first 3 posts if user toggled ON
      if (_settings.enableAiIllustration && generatedPosts.isNotEmpty) {
        for (var i = 0; i < generatedPosts.length && i < 3; i++) {
          _generationStatus =
              'Đang vẽ minh họa AI cho bài ${i + 1}/${generatedPosts.length.clamp(1, 3)}...';
          notifyListeners();
          try {
            await generateAiIllustrationForPost(generatedPosts[i].id);
          } catch (_) {
            // Keep crisp vector illustration fallback silently
          }
        }
      }

      return generatedPosts.length;
    } finally {
      _isGeneratingBatch = false;
      _generationStatus = '';
      notifyListeners();
    }
  }

  Future<void> generateAiIllustrationForPost(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;

    _generatingIllustrationPostId = postId;
    notifyListeners();

    try {
      final bytes = await _gemini.generateMedicalIllustration(
        prompt: post.aiImagePrompt,
        settings: _settings,
      );
      final savedPath = await _storage.saveBinaryAsset(
        bytes,
        'ai_${post.id}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await updatePost(post.copyWith(aiImagePath: savedPath));
    } finally {
      _generatingIllustrationPostId = null;
      notifyListeners();
    }
  }

  Future<void> generateScientificFigureForPost(
    String postId, {
    ScientificVisualType? preferredType,
  }) async {
    final post = findPostById(postId);
    if (post == null) return;

    _generatingFigurePostId = postId;
    notifyListeners();

    try {
      final figure = await _gemini.generateScientificFigure(
        post: post,
        settings: _settings,
        preferredType: preferredType,
      );
      await updatePost(
        post.copyWith(
          scientificFigure: figure,
          clearAiImagePath: true,
        ),
      );
    } finally {
      _generatingFigurePostId = null;
      notifyListeners();
    }
  }

  Future<void> switchFigureType(
    String postId,
    ScientificVisualType type,
  ) async {
    final post = findPostById(postId);
    if (post == null) return;
    final updatedFigure = post.effectiveFigure.copyWith(type: type);
    await updatePost(
      post.copyWith(
        scientificFigure: updatedFigure,
        clearAiImagePath: true,
      ),
    );
  }

  Future<void> clearAiIllustration(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(post.copyWith(clearAiImagePath: true));
  }

  Future<String> refinePostWithAi(String postId, String instruction) async {
    final post = findPostById(postId);
    if (post == null) throw Exception('Không tìm thấy bài viết.');

    _refiningPostId = postId;
    notifyListeners();

    try {
      final refined = await _gemini.refinePostText(
        post: post,
        instruction: instruction,
        settings: _settings,
      );
      await updatePost(post.copyWith(mainText: refined));
      return refined;
    } finally {
      _refiningPostId = null;
      notifyListeners();
    }
  }

  Future<DateTime> approveAndSchedulePost(
    String postId, {
    DateTime? customDateTime,
  }) async {
    final post = findPostById(postId);
    if (post == null) throw Exception('Không tìm thấy bài viết.');

    final slot = customDateTime ?? computeNextAvailableSlot();
    await updatePost(
      post.copyWith(status: PostStatus.scheduled, scheduledAt: slot),
    );
    return slot;
  }

  Future<void> rejectPost(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(
      post.copyWith(status: PostStatus.rejected, clearScheduledAt: true),
    );
  }

  Future<void> togglePauseScheduledPost(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;
    final nextStatus = post.status == PostStatus.paused
        ? PostStatus.scheduled
        : PostStatus.paused;
    await updatePost(post.copyWith(status: nextStatus));
  }

  Future<void> reschedulePost(String postId, DateTime newDateTime) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(
      post.copyWith(status: PostStatus.scheduled, scheduledAt: newDateTime),
    );
  }

  Future<void> updatePublishedDate(String postId, DateTime newDateTime) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(
      post.copyWith(
        status: PostStatus.published,
        publishedAt: newDateTime,
        scheduledAt: newDateTime,
      ),
    );
  }

  Future<void> swapScheduleOrder(String postIdA, String postIdB) async {
    final a = findPostById(postIdA);
    final b = findPostById(postIdB);
    if (a == null || b == null) return;
    final slotA = a.scheduledAt;
    final slotB = b.scheduledAt;
    if (slotA == null || slotB == null) return;

    _posts = _posts.map((p) {
      if (p.id == a.id) return p.copyWith(scheduledAt: slotB);
      if (p.id == b.id) return p.copyWith(scheduledAt: slotA);
      return p;
    }).toList();

    await _persistPostsAndNotify();
  }

  Future<void> markAsPublished(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(
      post.copyWith(
        status: PostStatus.published,
        publishedAt: DateTime.now(),
      ),
    );
  }

  Future<void> moveBackToReview(String postId) async {
    final post = findPostById(postId);
    if (post == null) return;
    await updatePost(
      post.copyWith(status: PostStatus.pendingReview, clearScheduledAt: true),
    );
  }

  Future<void> deletePostPermanently(String postId) async {
    _posts = _posts.where((p) => p.id != postId).toList();
    await _persistPostsAndNotify();
  }

  Future<void> rebalanceActiveSchedule() async {
    final active = activeScheduledPosts;
    if (active.length <= 1) return;

    final start = active.first.scheduledAt!;
    final updates = <String, DateTime>{};
    for (var i = 0; i < active.length; i++) {
      final target = DateTime(
        start.year,
        start.month,
        start.day,
        _settings.scheduleHour,
        _settings.scheduleMinute,
      ).add(Duration(days: i * _settings.intervalDays));
      updates[active[i].id] = target;
    }

    _posts = _posts.map((p) {
      final newDt = updates[p.id];
      return newDt != null ? p.copyWith(scheduledAt: newDt) : p;
    }).toList();

    await _persistPostsAndNotify();
  }

  Future<void> updatePost(ThreadPost updated) async {
    _posts = _posts.map((p) => p.id == updated.id ? updated : p).toList();
    await _persistPostsAndNotify();
  }

  Future<void> updateSettings(StudioSettings updated) async {
    _settings = updated;
    await _storage.saveSettings(_settings);
    notifyListeners();
    await NotificationService.instance.syncScheduledPosts(_posts, _settings);
  }

  Future<String> exportShareImage(Uint8List pngBytes, String postId) {
    return _storage.saveShareExport(pngBytes, postId);
  }

  Future<void> _persistAll() async {
    await _storage.saveTopics(_topics);
    await _storage.savePosts(_posts);
    notifyListeners();
    await NotificationService.instance.syncScheduledPosts(_posts, _settings);
  }

  Future<void> _persistPostsAndNotify() async {
    await _storage.savePosts(_posts);
    notifyListeners();
    await NotificationService.instance.syncScheduledPosts(_posts, _settings);
  }
}
