import 'package:flutter/material.dart';

import '../theme/app_icons.dart';

import '../theme/motion.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'pressable.dart';

enum ButtonVariant { primary, secondary, ghost, danger, dark }

/// The app's one button. Pill-shaped, with an optional leading icon, a
/// loading state that swaps the label for a spinner, and the press animation.
class AppButton extends StatelessWidget {
  final String label;
  final AppIconData? icon;
  final AppIconData? trailingIcon;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool loading;
  final bool expand;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = ButtonVariant.primary,
    this.loading = false,
    this.expand = true,
    this.height = 56,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.height = 56,
  }) : variant = ButtonVariant.secondary;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final (Color fg, Gradient? gradient, Color? bg, BoxBorder? border, List<BoxShadow>? shadow) = switch (variant) {
      ButtonVariant.primary => (AppColors.white, AppGradients.brand, null, null, null),
      ButtonVariant.dark => (AppColors.white, null, AppColors.ink, null, null),
      ButtonVariant.secondary => (AppColors.ink, null, AppColors.white, Border.all(color: AppColors.gray200, width: 1.4), null),
      ButtonVariant.ghost => (AppColors.blue, null, Colors.transparent, null, null),
      ButtonVariant.danger => (AppColors.white, null, AppColors.red, null, null),
    };

    final content = AnimatedSwitcher(
      duration: AppMotion.fast,
      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: a, child: c)),
      child: loading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[AppIcon(icon!, size: 20, color: fg), const SizedBox(width: 10)],
                Flexible(
                  child: Text(label, style: AppText.label.copyWith(color: fg), overflow: TextOverflow.ellipsis),
                ),
                if (trailingIcon != null) ...[const SizedBox(width: 8), AppIcon(trailingIcon!, size: 18, color: fg)],
              ],
            ),
    );

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Pressable(
        onTap: loading ? null : onPressed,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            gradient: gradient,
            color: bg,
            border: border,
            boxShadow: shadow,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}

/// Round icon-only button (back, share, close…). Always has a label for
/// screen readers.
class AppIconButton extends StatelessWidget {
  final AppIconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? color;
  final double size;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.filled = true,
    this.color,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onPressed,
        pressedScale: 0.9,
        semanticLabel: label,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled ? AppColors.white : Colors.transparent,
            shape: BoxShape.circle,
            border: filled ? Border.all(color: AppColors.gray200) : null,
          ),
          child: AppIcon(icon, size: 21, color: color ?? AppColors.ink),
        ),
      ),
    );
  }
}
