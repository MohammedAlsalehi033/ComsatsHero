import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../admin/admin_queue_screen.dart';
import '../auth/onboarding_screen.dart';
import '../auth/sign_in_screen.dart';
import '../papers/paper_tile.dart';
import '../shell/home_shell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Stream<List<Paper>>? _uploads;
  late final Future<bool> _isAdmin = context.services.auth.isAdmin();

  @override
  void initState() {
    super.initState();
    final me = context.services.auth.currentUser;
    if (me != null) _uploads = context.services.papers.myUploads(me.id);
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in any time with Google.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.services.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final me = context.services.auth.currentUser;
    if (me == null) return const SizedBox();
    final level = HeroLevel.of(me.saves);
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<Paper>>(
        stream: _uploads,
        builder: (context, snap) {
          final uploads = snap.data;
          final verified = uploads?.where((p) => p.isVerified).length;
          final pending = uploads?.where((p) => p.status == PaperStatus.pending).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 20, AppSpace.page, 32),
            children: [
              Row(
                children: [
                  UserAvatar(user: me, size: 72),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(me.displayName, style: AppText.headline.copyWith(fontSize: 24)),
                        const SizedBox(height: 6),
                        Pressable(
                          onTap: () async {
                            await Navigator.of(context)
                                .push(MaterialPageRoute(builder: (_) => const OnboardingScreen(editing: true)));
                            if (mounted) setState(() {});
                          },
                          semanticLabel: 'Edit roll number',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(me.rollNumber ?? 'Add roll number',
                                  style: AppText.bodySecondary.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: me.rollNumber == null ? AppColors.blue : AppColors.gray600)),
                              const SizedBox(width: 6),
                              const Icon(PhosphorIconsBold.pencilSimple, size: 15, color: AppColors.blue),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Stat(
                        value: uploads == null ? '–' : '${uploads.length}',
                        label: 'Uploaded',
                        icon: PhosphorIconsDuotone.uploadSimple),
                    const SizedBox(width: 10),
                    _Stat(
                        value: verified == null ? '–' : '$verified',
                        label: 'Verified',
                        icon: PhosphorIconsDuotone.sealCheck,
                        color: AppColors.green),
                    const SizedBox(width: 10),
                    _Stat(
                        value: level.name,
                        label: 'Hero level',
                        icon: PhosphorIconsDuotone.lightning,
                        color: AppColors.purple,
                        small: true),
                  ],
                ),
              ),
              SectionLabel('My uploads',
                  trailing: pending != null && pending > 0
                      ? Tag('$pending in review', fg: AppColors.yellow, bg: AppColors.yellowSoft)
                      : null),
              if (snap.hasError)
                const EmptyState(
                    icon: PhosphorIconsDuotone.wifiSlash,
                    title: 'Couldn’t load uploads',
                    message: 'Check your connection.')
              else if (uploads == null)
                const SkeletonList(count: 3)
              else if (uploads.isEmpty)
                EmptyState(
                  icon: PhosphorIconsDuotone.uploadSimple,
                  title: 'Nothing uploaded yet',
                  message: 'Got an old paper on your phone? Share it and earn your first save.',
                  action: TextButton.icon(
                    onPressed: () => HomeShell.of(context).openUpload(),
                    icon: const Icon(PhosphorIconsBold.plus),
                    label: const Text('Upload a paper'),
                  ),
                )
              else
                for (var i = 0; i < uploads.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntranceAnimation(index: i, child: _UploadTile(paper: uploads[i])),
                  ),
              const SectionLabel('Settings'),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    FutureBuilder<bool>(
                      future: _isAdmin,
                      builder: (_, s) => s.data == true
                          ? _SettingsRow(
                              icon: PhosphorIconsDuotone.shieldCheck,
                              label: 'Admin review',
                              trailing: StreamBuilder<List<Paper>>(
                                stream: context.services.papers.reviewQueue(),
                                builder: (_, q) => (q.data?.isNotEmpty ?? false)
                                    ? Tag('${q.data!.length}', fg: AppColors.white, bg: AppColors.red)
                                    : const SizedBox(),
                              ),
                              onTap: () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const AdminQueueScreen())),
                            )
                          : const SizedBox(),
                    ),
                    _SettingsRow(
                      icon: PhosphorIconsDuotone.identificationBadge,
                      label: 'Roll number',
                      onTap: () async {
                        await Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const OnboardingScreen(editing: true)));
                        if (mounted) setState(() {});
                      },
                    ),
                    _SettingsRow(
                      icon: PhosphorIconsDuotone.signOut,
                      label: 'Sign out',
                      danger: true,
                      onTap: _signOut,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(child: Text('Comsats Hero · made by students, for students', style: AppText.caption)),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  final bool small;
  const _Stat(
      {required this.value, required this.label, required this.icon, this.color = AppColors.blue, this.small = false});

  @override
  Widget build(BuildContext context) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 10),
              Text(value,
                  style: AppText.number.copyWith(fontSize: small ? 19 : 26),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(label, style: AppText.caption),
            ],
          ),
        ),
      );
}

class _UploadTile extends StatelessWidget {
  final Paper paper;
  const _UploadTile({required this.paper});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PaperTile(
          paper: paper,
          showUploader: false,
          trailing: Tag.status(paper.status),
          // Rejected papers have had their file removed, so there's nothing to open.
          onTap: paper.status == PaperStatus.rejected ? () {} : null,
        ),
        if (paper.status == PaperStatus.rejected && paper.rejectReason != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Row(
              children: [
                const Icon(PhosphorIconsFill.chatCircleText, color: AppColors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(paper.rejectReason!,
                      style: AppText.caption.copyWith(color: AppColors.red, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool danger;
  const _SettingsRow(
      {required this.icon, required this.label, required this.onTap, this.trailing, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.red : AppColors.ink;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticLabel: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: danger ? AppColors.red : AppColors.purple, size: 22),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppText.subtitle.copyWith(color: color))),
            if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
            if (!danger) const Icon(PhosphorIconsBold.caretRight, size: 16, color: AppColors.gray400),
          ],
        ),
      ),
    );
  }
}
