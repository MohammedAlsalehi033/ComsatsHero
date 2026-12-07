import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../shell/home_shell.dart';
import 'paper_tile.dart';

const _any = 'Any';
const _recentKey = 'recentSubjects';

class PapersScreen extends StatefulWidget {
  final ValueNotifier<String?> openSubject;
  const PapersScreen({super.key, required this.openSubject});

  @override
  State<PapersScreen> createState() => _PapersScreenState();
}

class _PapersScreenState extends State<PapersScreen> {
  final _search = TextEditingController();
  final _focus = FocusNode();
  Catalog? _catalog;
  Object? _catalogError;
  String? _subject;
  String _year = _any;
  String _type = _any;
  bool _newsHidden = false;
  List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
    _loadRecent();
    _search.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
    widget.openSubject.addListener(_onExternalSubject);
  }

  @override
  void dispose() {
    widget.openSubject.removeListener(_onExternalSubject);
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onExternalSubject() {
    final s = widget.openSubject.value;
    if (s != null) {
      _choose(s);
      widget.openSubject.value = null;
    }
  }

  Future<void> _loadCatalog() async {
    setState(() => _catalogError = null);
    try {
      final c = await context.services.catalog.load();
      if (mounted) setState(() => _catalog = c);
    } catch (e) {
      if (mounted) setState(() => _catalogError = e);
    }
  }

  Future<void> _loadRecent() async {
    final raw = await context.services.device.readPref(_recentKey);
    if (mounted && raw != null && raw.isNotEmpty) setState(() => _recent = raw.split('|'));
  }

  void _choose(String subject) {
    _focus.unfocus();
    _search.text = subject;
    setState(() {
      _subject = subject;
      _year = _any;
      _type = _any;
      _recent = [subject, ..._recent.where((r) => r != subject)].take(5).toList();
    });
    context.services.device.writePref(_recentKey, _recent.join('|'));
  }

  void _clear() {
    _search.clear();
    setState(() => _subject = null);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.services.auth.currentUser;
    final query = _search.text.trim();
    final typing = _subject == null && query.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 16, AppSpace.page, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hey ${user?.firstName ?? 'there'}', style: AppText.bodySecondary),
                            const SizedBox(height: 2),
                            Text('Find a paper', style: AppText.headline),
                          ],
                        ),
                      ),
                      if (user != null)
                        Pressable(
                          onTap: () => HomeShell.of(context).goTo(HomeTab.profile),
                          semanticLabel: 'Profile',
                          child: UserAvatar(user: user, size: 46),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SearchBox(controller: _search, focus: _focus, onClear: _clear),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 4, AppSpace.page, 32),
            sliver: SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.emphasized,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(a),
                    child: c,
                  ),
                ),
                child: _subject != null
                    ? _Results(
                        key: ValueKey('results-$_subject'),
                        subject: _subject!,
                        years: [_any, ...?_catalog?.years],
                        types: [_any, ...?_catalog?.types],
                        year: _year,
                        type: _type,
                        onYear: (v) => setState(() => _year = v),
                        onType: (v) => setState(() => _type = v),
                      )
                    : typing
                        ? _Suggestions(
                            key: const ValueKey('suggest'),
                            query: query,
                            catalog: _catalog,
                            error: _catalogError,
                            onRetry: _loadCatalog,
                            onPick: _choose,
                          )
                        : _Home(
                            key: const ValueKey('home'),
                            news: _newsHidden ? null : _catalog?.news.firstOrNull,
                            onHideNews: () => setState(() => _newsHidden = true),
                            recent: _recent,
                            onPick: _choose,
                          ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onClear;
  const _SearchBox({required this.controller, required this.focus, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final focused = focus.hasFocus;
    return AnimatedContainer(
      duration: AppMotion.fast,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: focused ? AppColors.blue : AppColors.gray200, width: focused ? 1.6 : 1),
        boxShadow: focused ? [BoxShadow(color: AppColors.blue.withValues(alpha: 0.12), blurRadius: 16)] : AppShadows.card,
      ),
      child: TextField(
        controller: controller,
        focusNode: focus,
        textInputAction: TextInputAction.search,
        style: AppText.body.copyWith(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Search a subject, e.g. Linear Algebra',
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 18, right: 10),
            child: Icon(PhosphorIconsBold.magnifyingGlass, size: 20, color: AppColors.gray600),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: onClear,
                  icon: const Icon(PhosphorIconsFill.xCircle, color: AppColors.gray400),
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- home

class _Home extends StatelessWidget {
  final String? news;
  final VoidCallback onHideNews;
  final List<String> recent;
  final ValueChanged<String> onPick;
  const _Home({super.key, required this.news, required this.onHideNews, required this.recent, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          child: news == null
              ? const SizedBox(width: double.infinity)
              : Padding(padding: const EdgeInsets.only(top: 18), child: _NewsCard(text: news!, onClose: onHideNews)),
        ),
        if (recent.isNotEmpty) ...[
          const SectionLabel('Jump back in'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in recent)
                Pressable(
                  onTap: () => onPick(r),
                  pressedScale: 0.94,
                  semanticLabel: r,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.gray200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(PhosphorIconsRegular.clockCounterClockwise, size: 16, color: AppColors.gray600),
                        const SizedBox(width: 6),
                        Text(r, style: AppText.label.copyWith(fontSize: 14, color: AppColors.gray700)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        SectionLabel('Fresh this week', trailing: const Icon(PhosphorIconsFill.sparkle, size: 16, color: AppColors.yellowBright)),
        StreamBuilder<List<Paper>>(
          stream: s.papers.recentlyVerified(),
          builder: (context, snap) {
            if (snap.hasError) {
              return const EmptyState(
                  icon: PhosphorIconsDuotone.wifiSlash, title: 'Couldn’t load papers', message: 'Check your connection.');
            }
            if (!snap.hasData) return const SkeletonList(count: 3);
            final papers = snap.data!;
            if (papers.isEmpty) {
              return const EmptyState(
                icon: PhosphorIconsDuotone.files,
                title: 'No papers yet',
                message: 'Be the first hero: upload a past paper.',
              );
            }
            return Column(
              children: [
                for (var i = 0; i < papers.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntranceAnimation(index: i, child: PaperTile(paper: papers[i])),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  final String text;
  final VoidCallback onClose;
  const _NewsCard({required this.text, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.brandGlow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(PhosphorIconsFill.megaphoneSimple, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ANNOUNCEMENT', style: AppText.overline.copyWith(color: AppColors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 4),
                Text(text, style: AppText.body.copyWith(color: AppColors.white, fontWeight: FontWeight.w700, height: 1.4)),
                const SizedBox(height: 10),
                Pressable(
                  onTap: () => HomeShell.of(context).goTo(HomeTab.exams),
                  semanticLabel: 'Open exam timetable',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Open timetable', style: AppText.label.copyWith(color: AppColors.white, fontSize: 14)),
                      const SizedBox(width: 4),
                      const Icon(PhosphorIconsBold.arrowRight, color: AppColors.white, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: onClose,
            icon: Icon(PhosphorIconsBold.x, color: AppColors.white.withValues(alpha: 0.8), size: 18),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- suggestions

class _Suggestions extends StatelessWidget {
  final String query;
  final Catalog? catalog;
  final Object? error;
  final VoidCallback onRetry;
  final ValueChanged<String> onPick;
  const _Suggestions({super.key, required this.query, required this.catalog, required this.error, required this.onRetry, required this.onPick});

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return EmptyState(
        icon: PhosphorIconsDuotone.wifiSlash,
        title: 'Couldn’t load subjects',
        message: 'Check your connection and try again.',
        action: AppButton.secondary(label: 'Try again', onPressed: onRetry, expand: false, icon: PhosphorIconsBold.arrowClockwise),
      );
    }
    if (catalog == null) return const Padding(padding: EdgeInsets.only(top: 16), child: SkeletonList(count: 4, itemHeight: 52));
    final q = query.toLowerCase();
    final matches = catalog!.subjects.where((s) => s.toLowerCase().contains(q)).toList()
      ..sort((a, b) => (a.toLowerCase().startsWith(q) ? 0 : 1).compareTo(b.toLowerCase().startsWith(q) ? 0 : 1));
    if (matches.isEmpty) {
      return EmptyState(
        icon: PhosphorIconsDuotone.magnifyingGlass,
        title: 'No subject called “$query”',
        message: 'Try a shorter word, like “Data” or “Calculus”.',
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (final m in matches.take(8))
              Pressable(
                onTap: () => onPick(m),
                pressedScale: 0.98,
                semanticLabel: m,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    children: [
                      const Icon(PhosphorIconsRegular.bookOpenText, size: 20, color: AppColors.purple),
                      const SizedBox(width: 12),
                      Expanded(child: _Highlighted(text: m, query: query)),
                      const Icon(PhosphorIconsRegular.arrowUpLeft, size: 16, color: AppColors.gray400),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bolds the part of [text] that matches what was typed.
class _Highlighted extends StatelessWidget {
  final String text;
  final String query;
  const _Highlighted({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    final i = text.toLowerCase().indexOf(query.toLowerCase());
    final base = AppText.body.copyWith(color: AppColors.gray700);
    if (i < 0) return Text(text, style: base);
    return Text.rich(TextSpan(style: base, children: [
      TextSpan(text: text.substring(0, i)),
      TextSpan(text: text.substring(i, i + query.length), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
      TextSpan(text: text.substring(i + query.length)),
    ]));
  }
}

// ---------------------------------------------------------------- results

class _Results extends StatefulWidget {
  final String subject;
  final List<String> years;
  final List<String> types;
  final String year;
  final String type;
  final ValueChanged<String> onYear;
  final ValueChanged<String> onType;

  const _Results({
    super.key,
    required this.subject,
    required this.years,
    required this.types,
    required this.year,
    required this.type,
    required this.onYear,
    required this.onType,
  });

  @override
  State<_Results> createState() => _ResultsState();
}

class _ResultsState extends State<_Results> {
  late Stream<List<Paper>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.services.papers.verifiedPapers(widget.subject);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Paper>>(
      stream: _stream,
      builder: (context, snap) {
        final all = snap.data ?? const <Paper>[];
        final shown = all
            .where((p) => (widget.year == _any || p.year == widget.year) && (widget.type == _any || p.type == widget.type))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            _filterRow('Year', widget.years, widget.year, widget.onYear),
            _filterRow('Type', widget.types, widget.type, widget.onType),
            const SizedBox(height: 10),
            if (snap.hasError)
              const EmptyState(
                  icon: PhosphorIconsDuotone.wifiSlash, title: 'Couldn’t load papers', message: 'Check your connection.')
            else if (!snap.hasData)
              const SkeletonList(count: 4)
            else ...[
              AnimatedSwitcher(
                duration: AppMotion.fast,
                child: Text(
                  '${shown.length} paper${shown.length == 1 ? '' : 's'}',
                  key: ValueKey(shown.length),
                  style: AppText.overline,
                ),
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                EmptyState(
                  icon: PhosphorIconsDuotone.ghost,
                  title: all.isEmpty ? 'No papers here yet' : 'Nothing for this filter',
                  message: all.isEmpty
                      ? 'Have this paper? Upload it and be the first to help.'
                      : 'Try “Any” year or type, or upload this one yourself.',
                  action: AppButton(
                    label: 'Upload a paper',
                    icon: PhosphorIconsBold.plus,
                    expand: false,
                    onPressed: () => HomeShell.of(context).openUpload(),
                  ),
                )
              else
                for (var i = 0; i < shown.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntranceAnimation(
                      key: ValueKey('${shown[i].id}-${widget.year}-${widget.type}'),
                      index: i,
                      child: PaperTile(paper: shown[i], showSubject: false),
                    ),
                  ),
            ],
          ],
        );
      },
    );
  }

  Widget _filterRow(String label, List<String> options, String value, ValueChanged<String> onChanged) => Row(
        children: [
          SizedBox(width: 44, child: Text(label, style: AppText.caption.copyWith(fontWeight: FontWeight.w700))),
          Expanded(child: ChoicePills(options: options, selected: value, onSelected: onChanged)),
        ],
      );
}
