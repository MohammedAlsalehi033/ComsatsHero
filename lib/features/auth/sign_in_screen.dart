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
      (AppIcons.magnifyingGlass, 'Find mids and finals'),
      (AppIcons.calendarCheck, 'Your exam timetable'),
      (AppIcons.lightning, 'Share a paper, save a classmate'),
    ];
    return Scaffold(
      body: Stack(
        children: [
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
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.blue,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: AppIcon(features[i].$1, color: AppColors.white, size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(features[i].$2, style: AppText.subtitle),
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
                            variant: ButtonVariant.secondary,
                            loading: _loading,
                            onPressed: _signIn,
                            icon: AppIcons.googleLogo,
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
