import 'package:flutter/material.dart';

import 'tokens.dart';

/// Satoshi everywhere, in Light, Regular and Medium only. Headings get
/// tighter tracking as they grow; nothing is uppercase or widely spaced.
class AppText {
  AppText._();

  static const family = 'Satoshi';

  /// Big moments: sign-in, success screens.
  static const display = TextStyle(
    fontFamily: family,
    fontSize: 36,
    fontWeight: FontWeight.w500,
    height: 1.08,
    letterSpacing: -1.6,
    color: AppColors.ink,
  );

  /// Screen titles.
  static const headline = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w500,
    height: 1.12,
    letterSpacing: -1.1,
    color: AppColors.ink,
  );

  /// Card titles, sheet titles.
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: -0.5,
    color: AppColors.ink,
  );

  /// List item titles.
  static const subtitle = TextStyle(
    fontFamily: family,
    fontSize: 15.5,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: -0.3,
    color: AppColors.ink,
  );

  static const body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: -0.15,
    color: AppColors.ink,
  );

  static const bodySecondary = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: -0.1,
    color: AppColors.gray600,
  );

  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: -0.05,
    color: AppColors.gray600,
  );

  /// Buttons and chips.
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: -0.2,
  );

  /// Section headers: sentence case, medium, slightly tight.
  static const section = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: -0.3,
    color: AppColors.ink,
  );

  /// Numbers in stats and ranks: light and tight.
  static const number = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w300,
    height: 1.0,
    letterSpacing: -1.2,
    color: AppColors.ink,
  );
}
