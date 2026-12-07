import 'package:flutter/material.dart';

import 'tokens.dart';

/// Satoshi everywhere. The personality comes from contrast:
/// heavy, tightly tracked headlines over relaxed, airy body text, and small
/// spaced-out uppercase labels.
class AppText {
  AppText._();

  static const family = 'Satoshi';

  /// Big moments: onboarding, success screens. Black, very tight.
  static const display = TextStyle(
    fontFamily: family,
    fontSize: 36,
    fontWeight: FontWeight.w900,
    height: 1.04,
    letterSpacing: -1.6,
    color: AppColors.ink,
  );

  /// Screen titles.
  static const headline = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w900,
    height: 1.1,
    letterSpacing: -1.0,
    color: AppColors.ink,
  );

  /// Card titles, sheet titles.
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.4,
    color: AppColors.ink,
  );

  /// List item titles.
  static const subtitle = TextStyle(
    fontFamily: family,
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  static const body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.55,
    letterSpacing: 0.1,
    color: AppColors.ink,
  );

  static const bodySecondary = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
    letterSpacing: 0.1,
    color: AppColors.gray600,
  );

  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.15,
    color: AppColors.gray600,
  );

  /// Buttons and chips.
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
  );

  /// Section headers: small, bold, widely spaced capitals.
  static const overline = TextStyle(
    fontFamily: family,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 1.6,
    color: AppColors.gray600,
  );

  /// Numbers in stats and ranks.
  static const number = TextStyle(
    fontFamily: family,
    fontSize: 26,
    fontWeight: FontWeight.w900,
    height: 1.0,
    letterSpacing: -1.0,
    color: AppColors.ink,
  );
}
