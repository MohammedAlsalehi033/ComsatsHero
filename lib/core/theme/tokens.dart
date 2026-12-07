import 'package:flutter/material.dart';

/// Design tokens for Comsats Hero.
///
/// Brand: the COMSATS blue → purple gradient is the signature. It is used
/// sparingly (primary actions, hero cards, the active tab) so it stays
/// special; everything else is calm neutrals.
class AppColors {
  AppColors._();

  // Brand
  static const blue = Color(0xFF115EA6);
  static const indigo = Color(0xFF2B4795); // middle stop of the brand gradient
  static const purple = Color(0xFF4B2980);
  static const blueSoft = Color(0xFFE7F0FA);
  static const purpleSoft = Color(0xFFEFEAF7);

  // Neutrals
  static const ink = Color(0xFF1E1E1E); // primary text, dark surfaces
  static const white = Color(0xFFFEFEFE); // cards, text on brand
  static const background = Color(0xFFF5F4F9); // page, faintly tinted
  static const gray900 = Color(0xFF1E1E1E);
  static const gray700 = Color(0xFF45444F);
  static const gray600 = Color(0xFF5D5C68); // secondary text (AA on white)
  static const gray400 = Color(0xFF9B9AA6);
  static const gray300 = Color(0xFFCFCED8);
  static const gray200 = Color(0xFFE6E5EC); // borders
  static const gray100 = Color(0xFFF0EFF5);

  // Semantic: a strong tone for text/icons and a soft tone for fills.
  static const green = Color(0xFF16794C);
  static const greenSoft = Color(0xFFDDF5E8);
  static const red = Color(0xFFC62F35);
  static const redSoft = Color(0xFFFDE5E6);
  static const yellow = Color(0xFF8A5A00);
  static const yellowSoft = Color(0xFFFFF1CC);
  static const yellowBright = Color(0xFFFFC23D); // stars, crowns, confetti
}

class AppGradients {
  AppGradients._();

  /// The signature gradient, exactly as specified in Figma (left → right).
  static const brand = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.blue, AppColors.indigo, AppColors.purple],
    stops: [0.0, 0.49, 1.0],
  );

  /// Same hues, lighter: for tinted backgrounds behind brand content.
  static const brandSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.blueSoft, AppColors.purpleSoft],
  );

  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD66B), Color(0xFFF5A524)],
  );
}

class AppRadius {
  AppRadius._();
  static const double sm = 10; // small tags, thumbnails
  static const double md = 16; // inputs, list tiles
  static const double lg = 22; // cards
  static const double xl = 28; // sheets, hero cards
  static const double pill = 999; // buttons, chips: round and friendly
}

class AppSpace {
  AppSpace._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double page = 20; // horizontal page padding
}

class AppShadows {
  AppShadows._();
  static const card = [
    BoxShadow(color: Color(0x0F1E1E3C), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const brandGlow = [
    BoxShadow(color: Color(0x404B2980), blurRadius: 22, offset: Offset(0, 10)),
  ];
}
