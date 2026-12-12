import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Design tokens taken from the VenueEase registration Figma frames.
class AppColors {
  AppColors._();

  static const scaffold = Color(0xFFECEAE4);
  static const ink = Color(0xFF15170F);
  static const label = Color(0xFF4A4C43);
  static const muted = Color(0xFF5E5F56);
  static const inputFill = Color(0xFFFBFAF7);
  static const border = Color(0xFF8E8A7F);
  static const error = Color(0xFFB4321F);
  static const button = Color(0xFF1C1F17);
  static const lime = Color(0xFFD6F35B);
  static const divider = Color(0xFFCFCBC1);
  static const sheet = Color(0xFFFBFAF7);
  static const sheetGroup = Color(0xFFECEAE4);
  static const cancelFill = Color(0xFFE2DFD7);
  static const errorSoft = Color(0xFFF4DCD6);
  static const dim = Color(0x8C1C1F17); // #1C1F17 @ 55%
  static const dashedStroke = Color(0x804A4C43); // #4A4C43 @ 50%
}

/// Geist text styles (font size / weight / letter spacing / line height).
class AppText {
  AppText._();

  static bool get _isFlutterTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  static TextStyle _geist(
    double size,
    int weight,
    Color color, {
    double letterSpacing = 0,
    required double lineHeight,
  }) {
    return TextStyle(
      fontFamily: 'Geist',
      fontSize: size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      // Applying FontVariation to the non-variable Ahem test font causes an
      // access violation in Windows flutter_tester; keep it active at runtime.
      fontVariations: _isFlutterTest
          ? null
          : [FontVariation('wght', weight.toDouble())],
      letterSpacing: letterSpacing,
      height: lineHeight / size,
      color: color,
    );
  }

  static final headline = _geist(
    30,
    500,
    AppColors.ink,
    letterSpacing: -0.9,
    lineHeight: 33,
  );
  static final body = _geist(15, 400, AppColors.label, lineHeight: 21.75);
  static final rowTitle = _geist(
    17,
    500,
    AppColors.ink,
    letterSpacing: -0.17,
    lineHeight: 21.25,
  );
  static final caption = _geist(13, 400, AppColors.muted, lineHeight: 18.2);
  static final error = _geist(13, 400, AppColors.error, lineHeight: 18.2);
  static final fieldLabel = _geist(14, 500, AppColors.label, lineHeight: 16.8);
  static final fieldValue = _geist(15, 400, AppColors.ink, lineHeight: 21.75);
  static final fieldHint = _geist(15, 400, AppColors.muted, lineHeight: 21.75);
  static final button = _geist(14, 500, Colors.white, lineHeight: 16.8);
  static final link = _geist(14, 600, AppColors.ink, lineHeight: 16.8);
  static final wordmark = _geist(
    17,
    500,
    AppColors.ink,
    letterSpacing: -0.17,
    lineHeight: 21.25,
  );
  static final bannerTitle = _geist(14, 500, Colors.white, lineHeight: 16.8);
  static final bannerSubtitle = _geist(13, 400, Colors.white, lineHeight: 18.2);
  static final sheetTitle = _geist(
    22,
    500,
    AppColors.ink,
    letterSpacing: -0.44,
    lineHeight: 26.4,
  );
  static final sheetOption = _geist(14, 500, AppColors.ink, lineHeight: 16.8);
  static final splashWordmark = _geist(
    27,
    500,
    AppColors.ink,
    letterSpacing: -0.54,
    lineHeight: 32,
  );
  static final splashStatus = _geist(14, 400, AppColors.ink, lineHeight: 19.6);
  static final loginHero = _geist(
    36,
    500,
    AppColors.ink,
    letterSpacing: -1.08,
    lineHeight: 38.88,
  );
  static final networkBannerTitle = _geist(
    14,
    600,
    AppColors.ink,
    lineHeight: 18.2,
  );
}
