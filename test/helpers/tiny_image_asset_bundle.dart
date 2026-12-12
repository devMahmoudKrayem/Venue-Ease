import 'dart:convert';

import 'package:flutter/services.dart';

/// Test-only asset bundle that serves a tiny valid PNG for image assets so
/// widget tests never decode the large production photos (which can crash the
/// headless `flutter_tester` on some machines). All other assets (fonts,
/// manifests) are delegated to [rootBundle].
class TinyImageAssetBundle extends CachingAssetBundle {
  static final Uint8List _onePixelPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
  );

  static bool _isImage(String key) {
    final lower = key.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg');
  }

  @override
  Future<ByteData> load(String key) async {
    if (_isImage(key)) {
      return ByteData.sublistView(_onePixelPng);
    }
    return rootBundle.load(key);
  }
}
