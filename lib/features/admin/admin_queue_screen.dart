import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import 'admin_review_screen.dart';

class AdminQueueScreen extends StatefulWidget {
  const AdminQueueScreen({super.key});

  @override
  State<AdminQueueScreen> createState() => _AdminQueueScreenState();
}

class _AdminQueueScreenState extends State<AdminQueueScreen> {
  late final Stream<List<Paper>> _queue = context.services.papers.reviewQueue();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: AppIconButton(icon: PhosphorIconsBold.arrowLeft, label: 'Back', onPressed: () => Navigator.pop(context)),
        ),
        title: const Text('Review queue'),
      ),
      body: StreamBuilder<List<Paper>>(
        stream: _queue,
        builder: (context, snap) {
          if (snap.hasError) {
            return const EmptyState(icon: PhosphorIconsDuotone.wifiSlash, title: 'Couldn’t load the queue', message: 'Check your connection.');
          }
          final q = snap.data;
          if (q == null) return const Padding(padding: EdgeInsets.all(20), child: SkeletonList(count: 4, itemHeight: 104));
          if (q.isEmpty) {
            return const EmptyState(
              icon: PhosphorIconsDuotone.checkCircle,
              title: 'All caught up',
              message: 'No papers waiting. Nice work, admin hero.',
            );
          }
          // Papers in the queue that share subject, year and type with another.
          final keyCount = <String, int>{};
          for (final p in q) {
            final k = '${p.subject}|${p.year}|${p.type}';
            keyCount[k] = (keyCount[k] ?? 0) + 1;
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Text('${q.length} WAITING · OLDEST FIRST', style: AppText.overline),
              const SizedBox(height: 12),
              for (var i = 0; i < q.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EntranceAnimation(
                    index: i,
                    child: _QueueCard(paper: q[i], dupInQueue: keyCount['${q[i].subject}|${q[i].year}|${q[i].type}']! > 1),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  final Paper paper;
  final bool dupInQueue;
  const _QueueCard({required this.paper, required this.dupInQueue});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = typeColors(paper.type);
    return AppCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminReviewScreen(paper: paper))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(paper.subject, style: AppText.subtitle)),
              const SizedBox(width: 8),
              Text(timeAgo(paper.uploadedAt), style: AppText.caption),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Tag(paper.type, fg: fg, bg: bg),
              Tag(paper.year, fg: AppColors.gray700, bg: AppColors.gray100),
              Tag(paper.uploaderName ?? paper.uploaderId, fg: AppColors.gray700, bg: AppColors.gray100, icon: PhosphorIconsFill.user),
              if (dupInQueue) const Tag('Possible duplicate', fg: AppColors.yellow, bg: AppColors.yellowSoft, icon: PhosphorIconsFill.copy),
            ],
          ),
        ],
      ),
    );
  }
}
