import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/pickers.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../shell/home_shell.dart';

const _sectionKey = 'examSection';
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  String? _section;
  bool _loadingPref = true;
  Stream<ExamTimetable>? _stream;

  @override
  void initState() {
    super.initState();
    context.services.device.readPref(_sectionKey).then((s) {
      if (!mounted) return;
      setState(() {
        _loadingPref = false;
        if (s != null) _select(s, save: false);
      });
    });
  }

  void _select(String section, {bool save = true}) {
    _section = section;
    _stream = context.services.exams.timetable(section);
    if (save) context.services.device.writePref(_sectionKey, section);
  }

  Future<void> _pickSection() async {
    final sections = await context.services.exams.sections();
    if (!mounted) return;
    final s = await showSearchPicker(context,
        title: 'Choose your section', items: sections, selected: _section, hint: 'Search, e.g. BSE-5A');
    if (s != null) setState(() => _select(s));
  }

  void _share(ExamTimetable t) {
    final lines = t.exams.map((e) => '• ${e.course}: ${e.dateText}, ${e.timeText}, room ${e.room}').join('\n');
    final text = 'Exam timetable for ${t.section}\n$lines\n\nvia Comsats Hero';
    context.services.device.share(text);
    showToast(context, 'Share sheet opened', icon: PhosphorIconsFill.shareNetwork);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: StreamBuilder<ExamTimetable>(
        stream: _stream,
        builder: (context, snap) {
          final t = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 16, AppSpace.page, 32),
            children: [
              Row(
                children: [
                  Expanded(child: Text('Exams', style: AppText.headline)),
                  if (t != null && t.exams.isNotEmpty)
                    AppIconButton(icon: PhosphorIconsBold.shareNetwork, label: 'Share timetable', onPressed: () => _share(t)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Pressable(
                    onTap: _pickSection,
                    semanticLabel: 'Change section',
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppRadius.pill)),
                      child: Row(
                        children: [
                          const Icon(PhosphorIconsFill.usersThree, color: AppColors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(_section == null ? 'Choose section' : 'Section $_section',
                              style: AppText.label.copyWith(color: AppColors.white, fontSize: 14)),
                          const SizedBox(width: 6),
                          const Icon(PhosphorIconsBold.caretDown, color: AppColors.white, size: 14),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (t?.updatedAt != null)
                    Flexible(child: Text('Updated ${timeAgo(t!.updatedAt!)}', style: AppText.caption)),
                ],
              ),
              const SizedBox(height: 20),
              if (_loadingPref)
                const SkeletonList(count: 3)
              else if (_section == null)
                EmptyState(
                  icon: PhosphorIconsDuotone.calendarDots,
                  title: 'Which section are you in?',
                  message: 'Pick it once and we’ll remember it. Your exams show up here.',
                  action: AppButton(
                      label: 'Choose section', icon: PhosphorIconsBold.usersThree, expand: false, onPressed: _pickSection),
                )
              else if (snap.hasError)
                const EmptyState(
                    icon: PhosphorIconsDuotone.wifiSlash, title: 'Couldn’t load the timetable', message: 'Check your connection.')
              else if (t == null)
                Column(children: const [Skeleton(height: 190, radius: AppRadius.xl), SizedBox(height: 16), SkeletonList(count: 3)])
              else if (t.exams.isEmpty)
                const EmptyState(
                  icon: PhosphorIconsDuotone.confetti,
                  title: 'No exams listed',
                  message: 'Nothing scheduled for this section yet. Check back when the timetable is out.',
                )
              else
                ..._timeline(t.exams),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _timeline(List<ExamEntry> exams) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final upcoming = exams.where((e) => e.date == null || !e.date!.isBefore(todayDate)).toList();
    final next = upcoming.isNotEmpty ? upcoming.first : null;
    return [
      if (next != null) EntranceAnimation(index: 0, child: _NextExamCard(exam: next, today: todayDate)),
      const SectionLabel('All exams'),
      for (var i = 0; i < exams.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: EntranceAnimation(
            index: i + 1,
            child: _ExamRow(exam: exams[i], past: exams[i].date != null && exams[i].date!.isBefore(todayDate)),
          ),
        ),
    ];
  }
}

String _countdown(DateTime date, DateTime today) {
  final d = date.difference(today).inDays;
  if (d == 0) return 'Today';
  if (d == 1) return 'Tomorrow';
  return 'In $d days';
}

class _NextExamCard extends StatelessWidget {
  final ExamEntry exam;
  final DateTime today;
  const _NextExamCard({required this.exam, required this.today});

  @override
  Widget build(BuildContext context) {
    Widget fact(String label, String value) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.caption.copyWith(color: AppColors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 2),
                Text(value,
                    style: AppText.subtitle.copyWith(color: AppColors.white, fontSize: 14.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.brandGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.yellowBright, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  exam.date == null ? 'NEXT UP' : _countdown(exam.date!, today).toUpperCase(),
                  style: AppText.overline.copyWith(color: AppColors.ink, letterSpacing: 1.2),
                ),
              ),
              const Spacer(),
              Icon(PhosphorIconsDuotone.timer, color: AppColors.white.withValues(alpha: 0.85)),
            ],
          ),
          const SizedBox(height: 14),
          Text(exam.course, style: AppText.headline.copyWith(color: AppColors.white, fontSize: 24)),
          const SizedBox(height: 16),
          Row(children: [
            fact('Date', exam.date == null ? exam.dateText : '${exam.date!.day} ${_months[exam.date!.month - 1]}'),
            const SizedBox(width: 8),
            fact('Time', exam.timeText.split(RegExp(r'\s*[–-]\s*')).first),
            const SizedBox(width: 8),
            fact('Room', exam.room),
          ]),
          const SizedBox(height: 14),
          Pressable(
            onTap: () => HomeShell.of(context).showSubject(exam.course),
            semanticLabel: 'Past papers for ${exam.course}',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(PhosphorIconsBold.files, color: AppColors.white, size: 18),
                const SizedBox(width: 8),
                Text('Practice with past papers', style: AppText.label.copyWith(color: AppColors.white, fontSize: 14)),
                const SizedBox(width: 4),
                const Icon(PhosphorIconsBold.arrowRight, color: AppColors.white, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamRow extends StatelessWidget {
  final ExamEntry exam;
  final bool past;
  const _ExamRow({required this.exam, required this.past});

  @override
  Widget build(BuildContext context) {
    final d = exam.date;
    return AnimatedOpacity(
      duration: AppMotion.fast,
      opacity: past ? 0.5 : 1,
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => HomeShell.of(context).showSubject(exam.course),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 60,
              decoration: BoxDecoration(gradient: AppGradients.brandSoft, borderRadius: BorderRadius.circular(14)),
              child: d == null
                  ? const Icon(PhosphorIconsDuotone.calendarBlank, color: AppColors.purple)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_days[d.weekday - 1], style: AppText.overline.copyWith(fontSize: 10, color: AppColors.purple)),
                        Text('${d.day}', style: AppText.number.copyWith(fontSize: 22, color: AppColors.purple)),
                      ],
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exam.course, style: AppText.subtitle),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _meta(PhosphorIconsRegular.clock, exam.timeText),
                      _meta(PhosphorIconsRegular.mapPin, 'Room ${exam.room}'),
                      if (d == null && exam.dateText.isNotEmpty) _meta(PhosphorIconsRegular.calendarBlank, exam.dateText),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 14, color: AppColors.gray600), const SizedBox(width: 4), Text(text, style: AppText.caption)],
      );
}
