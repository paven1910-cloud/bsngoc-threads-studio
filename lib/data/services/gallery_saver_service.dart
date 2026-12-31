import 'package:flutter/services.dart';

class GallerySaverService {
  static const _channel = MethodChannel('com.bsngocyhgt/gallery');

  /// Saves high-resolution PNG bytes directly into Android's
  /// Pictures/BSNgoc_Threads album so it immediately appears at the top of
  /// Gallery & Threads photo picker.
  static Future<String> savePngToGallery(
    Uint8List pngBytes, {
    required String postId,
  }) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final shortId = postId.length > 8 ? postId.substring(0, 8) : postId;
    final fileName = 'bsngocyhgt_${shortId}_$ts.png';

    final savedPath = await _channel.invokeMethod<String>('savePngToGallery', {
      'bytes': pngBytes,
      'fileName': fileName,
    });
    return savedPath ?? 'Pictures/BSNgoc_Threads/$fileName';
  }
}
