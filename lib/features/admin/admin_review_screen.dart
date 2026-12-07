import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/pickers.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../papers/paper_tile.dart';

class AdminReviewScreen extends StatefulWidget {
  final Paper paper;
  const AdminReviewScreen({super.key, required this.paper});

  @override
  State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends State<AdminReviewScreen> {
  late Paper _paper = widget.paper;
  late String _subject = _paper.subject, _year = _paper.year, _type = _paper.type;
  late Future<List<Paper>> _similar = context.services.papers.similarPapers(_paper);
  Catalog? _catalog;
  String? _busy; // which action is running

  @override
  void initState() {
    super.initState();
    context.services.catalog.load().then((c) {
      if (mounted) setState(() => _catalog = c);
    }).catchError((Object _) {});
  }

  bool get _dirty => _subject != _paper.subject || _year != _paper.year || _type != _paper.type;

  Future<void> _run(String action, Future<void> Function() fn, String done, {bool close = true}) async {
    setState(() => _busy = action);
    try {
      await fn();
      if (!mounted) return;
      showToast(context, done);
      if (close) Navigator.pop(context);
    } catch (e) {
      if (mounted) showToast(context, 'That didn’t work: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _saveDetails() {
    final papers = context.services.papers;
    return _run('save', () async {
      await papers.updateDetails(_paper, subject: _subject, year: _year, type: _type);
      _paper = _paper.copyWith(subject: _subject, year: _year, type: _type);
      _similar = papers.similarPapers(_paper);
    }, 'Details updated', close: false);
  }

  Future<void> _reject() async {
    const reasons = ['Blurry or unreadable', 'Wrong subject, year or type', 'Already uploaded', 'Not an exam paper', 'Pages missing'];
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Why not accept it?', style: AppText.title),
              const SizedBox(height: 4),
              Text('The uploader sees this reason in their profile.', style: AppText.bodySecondary),
              const SizedBox(height: 16),
              for (final r in reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppButton.secondary(label: r, height: 50, onPressed: () => Navigator.pop(ctx, r)),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !mounted) return;
    await _run('reject', () => context.services.papers.reject(_paper, reason), 'Rejected. The uploader will see why.');
  }

  Future<void> _block() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(PhosphorIconsDuotone.prohibit, color: AppColors.red, size: 36),
        title: Text('Block ${_paper.uploaderName ?? 'this user'}?'),
        content: const Text('They can’t upload any more, this paper is deleted and their saves reset to 0.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Block'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await _run('block', () => context.services.papers.blockUploader(_paper), 'User blocked');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final c = _catalog;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: AppIconButton(icon: PhosphorIconsBold.arrowLeft, label: 'Back', onPressed: () => Navigator.pop(context)),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review paper'),
            Text('by ${_paper.uploaderName ?? _paper.uploaderId} · ${timeAgo(_paper.uploadedAt)}', style: AppText.caption),
          ],
        ),
        actions: [
          AppIconButton(icon: PhosphorIconsBold.prohibit, label: 'Block uploader', color: AppColors.red, onPressed: _busy == null ? _block : null),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(height: 380, child: s.pdfViewer(_paper)),
          ),
          const SectionLabel('Details'),
          if (c == null)
            const SkeletonList(count: 2, itemHeight: 56)
          else ...[
            PickerField(
              label: 'Subject',
              value: _subject,
              onTap: () async {
                final v = await showSearchPicker(context, title: 'Subject', items: c.subjects, selected: _subject);
                if (v != null) setState(() => _subject = v);
              },
            ),
            const SizedBox(height: 14),
            ChoicePills(options: c.years.contains(_year) ? c.years : [_year, ...c.years], selected: _year, onSelected: (v) => setState(() => _year = v)),
            ChoicePills(options: c.types.contains(_type) ? c.types : [_type, ...c.types], selected: _type, onSelected: (v) => setState(() => _type = v)),
            if (_dirty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: AppButton.secondary(
                  label: 'Save changes',
                  icon: PhosphorIconsBold.floppyDisk,
                  loading: _busy == 'save',
                  onPressed: _busy == null ? _saveDetails : null,
                  height: 50,
                ),
              ),
          ],
          FutureBuilder<List<Paper>>(
            future: _similar,
            builder: (_, snap) {
              final list = snap.data ?? const [];
              if (list.isEmpty) return const SizedBox();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Possible duplicates'),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.yellowSoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${list.length} paper${list.length == 1 ? '' : 's'} with the same subject, year and type.',
                          style: AppText.bodySecondary.copyWith(color: AppColors.yellow, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        for (final p in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PaperTile(paper: p, trailing: Tag.status(p.status)),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Reject',
                  icon: PhosphorIconsBold.x,
                  loading: _busy == 'reject',
                  onPressed: _busy == null ? _reject : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Approve',
                  icon: PhosphorIconsBold.check,
                  loading: _busy == 'approve',
                  onPressed: _busy == null
                      ? () => _run('approve', () async {
                            if (_dirty) {
                              await s.papers.updateDetails(_paper, subject: _subject, year: _year, type: _type);
                            }
                            await s.papers.verify(_paper);
                          }, 'Approved! ${_paper.uploaderName?.split(' ').first ?? 'The uploader'} earns +1 save.')
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
