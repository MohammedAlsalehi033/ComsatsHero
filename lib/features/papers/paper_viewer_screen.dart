import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

class PaperViewerScreen extends StatelessWidget {
  final Paper paper;
  const PaperViewerScreen({super.key, required this.paper});

  Future<void> _report(BuildContext context) async {
    const reasons = ['Wrong subject or year', 'Pages missing or blurry', 'Not an exam paper', 'Something else'];
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What’s wrong with this paper?', style: AppText.title),
              const SizedBox(height: 4),
              Text('An admin will take a look.', style: AppText.bodySecondary),
              const SizedBox(height: 16),
              for (final r in reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppButton.secondary(label: r, onPressed: () => Navigator.pop(ctx, r), height: 52),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !context.mounted) return;
    try {
      await context.services.papers.report(paper, reason);
      if (context.mounted) showToast(context, 'Thanks! An admin will check it.');
    } catch (_) {
      if (context.mounted) showToast(context, 'Couldn’t send the report. Try again.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final shareText = '${paper.subject} · ${paper.type} ${paper.year} past paper on Comsats Hero\n${paper.downloadUrl}';
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: AppIconButton(icon: PhosphorIconsBold.arrowLeft, label: 'Back', onPressed: () => Navigator.pop(context)),
        ),
        leadingWidth: 60,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(paper.subject, style: AppText.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${paper.type} · ${paper.year}${paper.uploaderName != null ? ' · saved by ${paper.uploaderName}' : ''}',
              style: AppText.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          AppIconButton(icon: PhosphorIconsRegular.flag, label: 'Report a problem', onPressed: () => _report(context)),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: s.pdfViewer(paper),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Download',
                  icon: PhosphorIconsBold.downloadSimple,
                  onPressed: () async {
                    if (paper.downloadUrl.isEmpty) {
                      showToast(context, 'Preview only: the real app downloads the PDF here.',
                          icon: PhosphorIconsFill.info);
                      return;
                    }
                    await s.device.openUrl(paper.downloadUrl);
                  },
                ),
              ),
              const SizedBox(width: 10),
              AppIconButton(
                icon: PhosphorIconsBold.shareNetwork,
                label: 'Share',
                size: 56,
                onPressed: () async {
                  if (paper.downloadUrl.isEmpty) {
                    showToast(context, 'Preview only: the real app opens the share sheet.', icon: PhosphorIconsFill.info);
                    return;
                  }
                  await s.device.share(shareText);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
