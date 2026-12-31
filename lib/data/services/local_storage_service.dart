import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_models.dart';
import 'seed_data.dart';

class LocalStorageService {
  static const _topicsKey = 'bsngoc_topics_v1';
  static const _postsKey = 'bsngoc_posts_v1';
  static const _settingsKey = 'bsngoc_settings_v1';

  Future<({
    List<TopicBatch> topics,
    List<ThreadPost> posts,
    StudioSettings settings,
  })> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final settingsRaw = prefs.getString(_settingsKey);
    final settings = settingsRaw != null
        ? StudioSettings.fromJson(
            jsonDecode(settingsRaw) as Map<String, dynamic>,
          )
        : const StudioSettings();

    final postsRaw = prefs.getString(_postsKey);
    final topicsRaw = prefs.getString(_topicsKey);

    if (postsRaw == null || topicsRaw == null) {
      final seeded = SeedData.createInitialData();
      await saveTopics(seeded.topics);
      await savePosts(seeded.posts);
      await saveSettings(settings);
      return (topics: seeded.topics, posts: seeded.posts, settings: settings);
    }

    final topics = (jsonDecode(topicsRaw) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(TopicBatch.fromJson)
        .toList();

    final posts = (jsonDecode(postsRaw) as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(ThreadPost.fromJson)
        .toList();

    return (topics: topics, posts: posts, settings: settings);
  }

  Future<void> saveTopics(List<TopicBatch> topics) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _topicsKey,
      jsonEncode(topics.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> savePosts(List<ThreadPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _postsKey,
      jsonEncode(posts.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveSettings(StudioSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<String> saveBinaryAsset(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/bsngoc_media');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final file = File('${folder.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> saveShareExport(Uint8List pngBytes, String postId) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/bsngocyhgt_${postId}_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  }
}
