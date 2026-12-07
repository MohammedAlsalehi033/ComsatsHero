import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_icons.dart';

import '../../data/models.dart';
import '../theme/motion.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'pressable.dart';

/// The hero-ninja mark (UIX Icons Sharp, MIT) in white on the brand gradient.
class HeroLogo extends StatelessWidget {
  final double size;
  const HeroLogo({super.key, this.size = 48});

  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="none" stroke="#FEFEFE" '
      'stroke-linecap="square" stroke-miterlimit="3.5" stroke-width="1.5" d="M8 21.5v-4c-2.5-1.75-3.5-4.25-3.5-7'
      'C4.5 6.25 7.75 3 12 3c4 0 7 2.75 7 6.75l1.5 3.5c.25.5-.1 1-.75 1H19v2.25c0 1.1-.9 2-2 2h-2v3M4.75 8.5h14'
      'm-14 0L2.5 11M5 13.25h15.25"/></svg>';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.18),
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: size >= 56 ? AppShadows.brandGlow : null,
      ),
      child: SvgPicture.string(_svg, semanticsLabel: 'Comsats Hero'),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final bool border;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color = AppColors.white,
    this.gradient,
    this.radius = AppRadius.lg,
    this.border = true,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border && gradient == null ? Border.all(color: AppColors.gray200) : null,
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, pressedScale: 0.98, child: box);
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Row(
          children: [
            Expanded(child: Text(text.toUpperCase(), style: AppText.overline)),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class UserAvatar extends StatelessWidget {
  final AppUser user;
  final double size;
  final bool onBrand;
  const UserAvatar({super.key, required this.user, this.size = 44, this.onBrand = false});

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Text(
        user.initials,
        style: AppText.label.copyWith(
          fontSize: size * 0.36,
          letterSpacing: -0.3,
          color: onBrand ? AppColors.purple : AppColors.blue,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: onBrand ? null : AppGradients.brandSoft,
        color: onBrand ? AppColors.white : null,
      ),
      child: user.photoUrl == null
          ? fallback
          : Image.network(user.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
    );
  }
}

/// Small rounded label: paper type, status, counts.
class Tag extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  final IconData? icon;
  const Tag(this.text, {super.key, required this.fg, required this.bg, this.icon});

  factory Tag.status(PaperStatus s) => switch (s) {
        PaperStatus.verified => Tag('Verified', fg: AppColors.green, bg: AppColors.greenSoft, icon: PhosphorIconsFill.sealCheck),
        PaperStatus.pending => Tag('In review', fg: AppColors.yellow, bg: AppColors.yellowSoft, icon: PhosphorIconsFill.hourglassMedium),
        PaperStatus.rejected => Tag('Not accepted', fg: AppColors.red, bg: AppColors.redSoft, icon: PhosphorIconsFill.xCircle),
      };

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
            Text(text, style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
          ],
        ),
      );
}

/// Colour per exam type, so lists scan quickly.
(Color fg, Color bg) typeColors(String type) => switch (type.toLowerCase()) {
      'final' || 'terminal' => (AppColors.purple, AppColors.purpleSoft),
      'mid' || 'midterm' => (AppColors.blue, AppColors.blueSoft),
      _ => (AppColors.green, AppColors.greenSoft),
    };

/// Single-select pill chips with an animated selection.
class ChoicePills extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final bool scroll;

  const ChoicePills({super.key, required this.options, required this.selected, required this.onSelected, this.scroll = true});

  @override
  Widget build(BuildContext context) {
    final pills = [
      for (final o in options)
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: Pressable(
            onTap: () => onSelected(o),
            pressedScale: 0.94,
            semanticLabel: o,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.standard,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: o == selected ? AppGradients.brand : null,
                color: o == selected ? null : AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: o == selected ? Colors.transparent : AppColors.gray200),
              ),
              child: Text(
                o,
                style: AppText.label.copyWith(fontSize: 14, color: o == selected ? AppColors.white : AppColors.gray700),
              ),
            ),
          ),
        ),
    ];
    return scroll
        ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: pills))
        : Wrap(children: pills);
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(gradient: AppGradients.brandSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: AppColors.purple),
            ),
            const SizedBox(height: 18),
            Text(title, style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: AppText.bodySecondary, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      );
}

/// Shimmering placeholder shown while data loads.
class Skeleton extends StatefulWidget {
  final double height;
  final double? width;
  final double radius;
  const Skeleton({super.key, required this.height, this.width, this.radius = AppRadius.lg});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + _c.value * 3, 0),
              end: Alignment(-0.5 + _c.value * 3, 0),
              colors: const [AppColors.gray100, Color(0xFFF8F7FB), AppColors.gray100],
            ),
          ),
        ),
      );
}

class SkeletonList extends StatelessWidget {
  final int count;
  final double itemHeight;
  const SkeletonList({super.key, this.count = 4, this.itemHeight = 76});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < count; i++)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Skeleton(height: itemHeight)),
        ],
      );
}

/// Fades and lifts a child into place, delayed by its index, so lists
/// arrive one item after another.
class EntranceAnimation extends StatelessWidget {
  final int index;
  final Widget child;
  const EntranceAnimation({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final delay = (index.clamp(0, 8)) * 0.07;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + (delay * 1000).round()),
      curve: Interval(delay / (0.42 + delay), 1, curve: AppMotion.emphasized),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: child),
      ),
      child: child,
    );
  }
}

/// Floating message with an icon. Use for confirmations and errors.
void showToast(BuildContext context, String message, {IconData? icon, bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Row(
      children: [
        Icon(icon ?? (error ? PhosphorIconsFill.warningCircle : PhosphorIconsFill.checkCircle),
            color: error ? const Color(0xFFFF8A8E) : const Color(0xFF7BE0AE), size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ],
    ),
  ));
}

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes} min ago';
  if (d.inDays < 1) return '${d.inHours} h ago';
  if (d.inDays == 1) return 'yesterday';
  if (d.inDays < 7) return '${d.inDays} days ago';
  if (d.inDays < 30) return '${(d.inDays / 7).floor()} wk ago';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${m[t.month - 1]} ${t.year}';
}
