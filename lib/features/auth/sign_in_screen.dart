import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories.dart';
import '../shell/home_shell.dart';
import 'onboarding_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);
    try {
      final result = await context.services.auth.signInWithGoogle();
      if (!mounted || result == null) return;
      final needsRoll = result.isNewUser || (result.user.rollNumber ?? '').isEmpty;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => needsRoll ? const OnboardingScreen() : const HomeShell()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) showToast(context, 'Couldn’t sign in. Check your connection and try again.', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const features = [
      (PhosphorIconsDuotone.magnifyingGlass, 'Find mids and finals', 'Search by subject, filter by year and type'),
      (PhosphorIconsDuotone.calendarCheck, 'Your exam timetable', 'Date, time and room for your section'),
      (PhosphorIconsDuotone.lightning, 'Be someone’s hero', 'Share a paper, save a classmate’s semester'),
    ];
    return Scaffold(
      body: Stack(
        children: [
          // Soft brand glow behind the top of the screen.
          Positioned(
            top: -160,
            left: -80,
            right: -80,
            child: Container(
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [AppColors.purple.withValues(alpha: 0.18), Colors.transparent]),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight - 44),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const EntranceAnimation(index: 0, child: HeroLogo(size: 64)),
                        const SizedBox(height: 32),
                        EntranceAnimation(
                          index: 1,
                          child: Text('Every past paper, one search away.', style: AppText.display),
                        ),
                        const SizedBox(height: 14),
                        EntranceAnimation(
                          index: 2,
                          child: Text(
                            'Shared by COMSATS students, checked by admins before anyone sees them.',
                            style: AppText.body.copyWith(color: AppColors.gray600, fontSize: 16),
                          ),
                        ),
                        const SizedBox(height: 28),
                        for (var i = 0; i < features.length; i++)
                          EntranceAnimation(
                            index: i + 3,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      gradient: AppGradients.brandSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(features[i].$1, color: AppColors.purple, size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(features[i].$2, style: AppText.subtitle),
                                        Text(features[i].$3, style: AppText.caption),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const Spacer(),
                        const SizedBox(height: 20),
                        EntranceAnimation(
                          index: 7,
                          child: AppButton(
                            label: 'Continue with Google',
                            variant: ButtonVariant.dark,
                            loading: _loading,
                            onPressed: _signIn,
                            icon: PhosphorIconsBold.googleLogo,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            'Your email is never shown to other students.',
                            style: AppText.caption,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
