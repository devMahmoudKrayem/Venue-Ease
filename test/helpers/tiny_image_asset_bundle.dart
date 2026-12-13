import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test-only asset bundle that serves a tiny valid PNG for image assets so
/// widget tests never decode large production photos inside `flutter_tester`.
/// All other assets (fonts, manifests) delegate to [rootBundle].
class TinyImageAssetBundle extends CachingAssetBundle {
  static final TinyImageAssetBundle instance = TinyImageAssetBundle();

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

/// Configures a deterministic test viewport and cleanly resets only the
/// overridden properties on teardown.
void configureTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
