import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/confetti.dart';
import '../../core/widgets/pickers.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

const _maxBytes = 5 * 1024 * 1024;

class UploadFlowScreen extends StatefulWidget {
  const UploadFlowScreen({super.key});

  @override
  State<UploadFlowScreen> createState() => _UploadFlowScreenState();
}

class _UploadFlowScreenState extends State<UploadFlowScreen> {
  int _step = 0; // 0 pages, 1 details, 2 review, 3 done
  bool _forward = true;
  final List<PickedPage> _pages = [];
  Catalog? _catalog;
  String? _subject, _year, _type;
  int _duplicates = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    context.services.catalog.load().then((c) {
      if (mounted) setState(() => _catalog = c);
    }).catchError((Object _) {});
  }

  int get _totalBytes => _pages.fold(0, (s, p) => s + p.sizeBytes);
  int get _pdfCount => _pages.where((p) => p.isPdf).length;

  String? get _pagesProblem {
    if (_pages.isEmpty) return null;
    if (_pdfCount > 0 && _pages.length > 1) return 'Use either photos or one PDF, not both.';
    if (_totalBytes > _maxBytes) return 'That’s over 5 MB. Remove a page or two.';
    return null;
  }

  bool get _canContinue => switch (_step) {
        0 => _pages.isNotEmpty && _pagesProblem == null,
        1 => _subject != null && _year != null && _type != null,
        _ => true,
      };

  Future<void> _add(Future<List<PickedPage>> Function() source) async {
    try {
      final added = await source();
      if (mounted && added.isNotEmpty) setState(() => _pages.addAll(added));
    } catch (_) {
      if (mounted) showToast(context, 'Couldn’t open that. Please try again.', error: true);
    }
  }

  Future<void> _checkDuplicates() async {
    if (_subject == null || _year == null || _type == null) return;
    final papers = await context.services.papers.verifiedPapers(_subject!).first;
    if (!mounted) return;
    setState(() => _duplicates = papers.where((p) => p.year == _year && p.type == _type).length);
  }

  void _go(int step) => setState(() {
        _forward = step > _step;
        _step = step;
      });

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await context.services.papers.upload(pages: _pages, subject: _subject!, year: _year!, type: _type!);
      if (mounted) _go(3);
    } catch (e) {
      if (mounted) showToast(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _restart() => setState(() {
        _pages.clear();
        _subject = _year = _type = null;
        _duplicates = 0;
        _forward = false;
        _step = 0;
      });

  @override
  Widget build(BuildContext context) {
    const titles = ['Add the pages', 'Paper details', 'Check and send'];
    final done = _step == 3;
    return PopScope(
      canPop: _step == 0 || done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_submitting) _go(_step - 1);
      },
      child: Scaffold(
        appBar: done
            ? null
            : AppBar(
                toolbarHeight: 72,
                leadingWidth: 60,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: AppIconButton(
                    icon: _step == 0 ? PhosphorIconsBold.x : PhosphorIconsBold.arrowLeft,
                    label: _step == 0 ? 'Close' : 'Back',
                    onPressed: () => _step == 0 ? Navigator.pop(context) : _go(_step - 1),
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('STEP ${_step + 1} OF 3', style: AppText.overline.copyWith(color: AppColors.purple)),
                    const SizedBox(height: 2),
                    Text(titles[_step], style: AppText.title),
                  ],
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: Stack(children: [
                                Container(height: 5, color: AppColors.gray200),
                                AnimatedContainer(
                                  duration: AppMotion.slow,
                                  curve: AppMotion.emphasized,
                                  height: 5,
                                  width: i <= _step ? 400 : 0,
                                  decoration: const BoxDecoration(gradient: AppGradients.brand),
                                ),
                              ]),
                            ),
                          ),
                          if (i < 2) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          top: done,
          child: AnimatedSwitcher(
            duration: AppMotion.medium,
            switchInCurve: AppMotion.emphasized,
            transitionBuilder: (child, anim) {
              final incoming = child.key == ValueKey(_step);
              final dx = (incoming == _forward) ? 0.12 : -0.12;
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(anim),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_step),
              child: switch (_step) {
                0 => _pagesStep(),
                1 => _detailsStep(),
                2 => _reviewStep(),
                _ => _doneStep(),
              },
            ),
          ),
        ),
        bottomNavigationBar: done
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: AppButton(
                    label: _step == 2 ? 'Send for review' : 'Continue',
                    icon: _step == 2 ? PhosphorIconsBold.paperPlaneTilt : null,
                    trailingIcon: _step == 2 ? null : PhosphorIconsBold.arrowRight,
                    loading: _submitting,
                    onPressed: !_canContinue
                        ? null
                        : () {
                            if (_step == 2) {
                              _submit();
                            } else {
                              if (_step == 1) _checkDuplicates();
                              _go(_step + 1);
                            }
                          },
                  ),
                ),
              ),
      ),
    );
  }

  // ------------------------------------------------------------ step 1

  Widget _pagesStep() {
    final d = context.services.device;
    final mb = _totalBytes / (1024 * 1024);
    final over = _totalBytes > _maxBytes;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _SourceTile(
                icon: PhosphorIconsDuotone.scan,
                label: 'Scan pages',
                hint: 'Camera, auto-crop',
                primary: true,
                onTap: () => _add(d.scanPages),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SourceTile(
                icon: PhosphorIconsDuotone.folderOpen,
                label: 'Choose files',
                hint: 'Photos or one PDF',
                onTap: () => _add(d.pickFiles),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (_pages.isEmpty)
          const EmptyState(
            icon: PhosphorIconsDuotone.images,
            title: 'No pages yet',
            message: 'Scan each page of the paper, or pick photos. We merge them into one PDF, in order.',
          )
        else ...[
          Row(
            children: [
              Expanded(child: Text('${_pages.length} page${_pages.length == 1 ? '' : 's'}', style: AppText.title)),
              Text('${mb.toStringAsFixed(1)} of 5 MB',
                  style: AppText.caption.copyWith(color: over ? AppColors.red : AppColors.gray600, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (_totalBytes / _maxBytes).clamp(0, 1).toDouble()),
              duration: AppMotion.slow,
              curve: AppMotion.emphasized,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: AppColors.gray200,
                color: over ? AppColors.red : (v > 0.8 ? AppColors.yellowBright : AppColors.blue),
              ),
            ),
          ),
          if (_pagesProblem != null) ...[
            const SizedBox(height: 12),
            _Notice(icon: PhosphorIconsFill.warningCircle, text: _pagesProblem!, fg: AppColors.red, bg: AppColors.redSoft),
          ],
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pages.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.74,
            ),
            itemBuilder: (_, i) => EntranceAnimation(
              key: ValueKey(_pages[i]),
              index: 0,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.gray200),
                        boxShadow: AppShadows.card,
                      ),
                      child: d.thumbnail(_pages[i]),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppRadius.pill)),
                      child: Text('${i + 1}', style: AppText.caption.copyWith(color: AppColors.white, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: Pressable(
                      onTap: () => setState(() => _pages.removeAt(i)),
                      pressedScale: 0.85,
                      semanticLabel: 'Remove page ${i + 1}',
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.background, width: 2.5),
                        ),
                        child: const Icon(PhosphorIconsBold.x, color: AppColors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ------------------------------------------------------------ step 2

  Widget _detailsStep() {
    final c = _catalog;
    if (c == null) {
      return const Padding(padding: EdgeInsets.all(20), child: SkeletonList(count: 3, itemHeight: 64));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        PickerField(
          label: 'Subject',
          value: _subject,
          placeholder: 'Which course is this?',
          onTap: () async {
            final s = await showSearchPicker(context, title: 'Subject', items: c.subjects, selected: _subject, hint: 'Search subjects');
            if (s != null) setState(() => _subject = s);
          },
        ),
        const SizedBox(height: 22),
        Text('Year', style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.gray700)),
        const SizedBox(height: 8),
        ChoicePills(options: c.years, selected: _year, onSelected: (v) => setState(() => _year = v), scroll: false),
        const SizedBox(height: 14),
        Text('Type', style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.gray700)),
        const SizedBox(height: 8),
        ChoicePills(options: c.types, selected: _type, onSelected: (v) => setState(() => _type = v), scroll: false),
      ],
    );
  }

  // ------------------------------------------------------------ step 3

  Widget _reviewStep() {
    final saves = context.services.auth.currentUser?.saves ?? 0;
    final level = HeroLevel.of(saves);
    Widget row(String k, String v, {bool last = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.gray100))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 96, child: Text(k, style: AppText.bodySecondary)),
              Expanded(child: Text(v, style: AppText.subtitle, textAlign: TextAlign.right)),
            ],
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            row('Subject', _subject ?? ''),
            row('Year · type', '$_year · $_type'),
            row('File', '${_pages.length} page${_pages.length == 1 ? '' : 's'} · ${(_totalBytes / 1048576).toStringAsFixed(1)} MB',
                last: true),
          ]),
        ),
        if (_duplicates > 0) ...[
          const SizedBox(height: 14),
          _Notice(
            icon: PhosphorIconsFill.copy,
            fg: AppColors.yellow,
            bg: AppColors.yellowSoft,
            text: '$_duplicates verified paper${_duplicates == 1 ? '' : 's'} already match${_duplicates == 1 ? 'es' : ''} this. '
                'Only send yours if it’s a different section’s paper.',
          ),
        ],
        const SizedBox(height: 14),
        AppCard(
          gradient: AppGradients.brandSoft,
          child: Row(
            children: [
              const Icon(PhosphorIconsDuotone.lightning, color: AppColors.purple, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(style: AppText.bodySecondary.copyWith(color: AppColors.gray700), children: [
                    const TextSpan(text: 'An admin checks it first. Once verified you earn '),
                    const TextSpan(text: '+1 save', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.purple)),
                    TextSpan(text: level.next == null ? '.' : ' toward ${HeroLevel.of(level.next!).name}.'),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ done

  Widget _doneStep() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: const BoxDecoration(
                    gradient: AppGradients.brand,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.brandGlow,
                  ),
                  child: const Icon(PhosphorIconsBold.paperPlaneTilt, color: AppColors.white, size: 46),
                ),
              ),
              const SizedBox(height: 28),
              const EntranceAnimation(index: 2, child: Text('Sent for review!', style: AppText.display, textAlign: TextAlign.center)),
              const SizedBox(height: 12),
              EntranceAnimation(
                index: 3,
                child: Text(
                  'Thanks for saving a classmate. We’ll let you know when an admin verifies it.',
                  style: AppText.body.copyWith(color: AppColors.gray600),
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(),
              EntranceAnimation(
                index: 4,
                child: AppButton(label: 'Upload another', icon: PhosphorIconsBold.plus, onPressed: _restart),
              ),
              const SizedBox(height: 8),
              AppButton(label: 'Done', variant: ButtonVariant.ghost, height: 48, onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
        const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final bool primary;
  final VoidCallback onTap;
  const _SourceTile({required this.icon, required this.label, required this.hint, required this.onTap, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final fg = primary ? AppColors.white : AppColors.ink;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: primary ? AppGradients.brand : null,
          color: primary ? null : AppColors.white,
          border: primary ? null : Border.all(color: AppColors.gray200),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: primary ? AppShadows.brandGlow : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: primary ? AppColors.white : AppColors.purple),
            const Spacer(),
            Text(label, style: AppText.subtitle.copyWith(color: fg)),
            Text(hint, style: AppText.caption.copyWith(color: primary ? AppColors.white.withValues(alpha: 0.8) : AppColors.gray600)),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color fg, bg;
  const _Notice({required this.icon, required this.text, required this.fg, required this.bg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: AppText.bodySecondary.copyWith(color: fg, fontWeight: FontWeight.w600))),
          ],
        ),
      );
}
