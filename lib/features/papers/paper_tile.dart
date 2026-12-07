import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import 'paper_viewer_screen.dart';

class PaperTile extends StatelessWidget {
  final Paper paper;
  final bool showSubject;
  final bool showUploader;
  final Widget? trailing;
  final VoidCallback? onTap;

  const PaperTile({super.key, required this.paper, this.showSubject = true, this.showUploader = true, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = typeColors(paper.type);
    final by = !showUploader || paper.uploaderName == null ? '' : ' · by ${_short(paper.uploaderName!)}';
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap ??
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PaperViewerScreen(paper: paper))),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 58,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(PhosphorIconsFill.fileText, color: fg, size: 22),
                const SizedBox(height: 2),
                Text(paper.type.toUpperCase(),
                    style: AppText.overline.copyWith(fontSize: 9.5, letterSpacing: 0.8, color: fg)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showSubject ? paper.subject : '${paper.type} · ${paper.year}',
                  style: AppText.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  showSubject ? '${paper.year}${showUploader ? by : ' · ${timeAgo(paper.uploadedAt)}'}' : 'Shared${by.replaceFirst(' ·', '')} · ${timeAgo(paper.uploadedAt)}',
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? const Icon(PhosphorIconsBold.caretRight, size: 18, color: AppColors.gray400),
        ],
      ),
    );
  }

  /// "Hamza Rafiq" → "Hamza R."
  static String _short(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length < 2 ? parts.first : '${parts.first} ${parts.last[0]}.';
  }
}
