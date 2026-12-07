import 'package:flutter/material.dart';

import 'app.dart';
import 'core/theme/tokens.dart';
import 'data/mock/mock_services.dart';
import 'features/admin/admin_queue_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/shell/home_shell.dart';
import 'features/upload/upload_flow_screen.dart';

/// Browser preview with sample data: no Firebase, nothing is saved.
/// Run with: flutter run -d chrome -t lib/main_preview.dart
///
/// Add ?screen=papers|exams|heroes|profile|upload|admin|onboarding to the
/// address to open straight on that screen, already signed in.
void main() {
  final screen = Uri.base.queryParameters['screen'];
  final Widget? home = switch (screen) {
    'papers' => const HomeShell(),
    'exams' => const HomeShell(initialTab: HomeTab.exams),
    'heroes' => const HomeShell(initialTab: HomeTab.heroes),
    'profile' => const HomeShell(initialTab: HomeTab.profile),
    'upload' => const UploadFlowScreen(),
    'admin' => const AdminQueueScreen(),
    'onboarding' => const OnboardingScreen(),
    _ => null,
  };
  runApp(ComsatsHeroApp(services: buildMockServices(signedIn: home != null), frame: _phoneFrame, home: home));
}

/// On a wide screen, show the app inside a phone-sized frame.
Widget _phoneFrame(BuildContext context, Widget? child) {
  final size = MediaQuery.sizeOf(context);
  if (size.width < 600) return child!;
  final height = (size.height - 48).clamp(560.0, 880.0);
  return ColoredBox(
    color: const Color(0xFFE9E7F2),
    child: Center(
      child: Container(
        width: 400,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.ink, width: 8),
          boxShadow: const [BoxShadow(color: Color(0x332B1A55), blurRadius: 60, offset: Offset(0, 24))],
        ),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(size: Size(384, height - 16), padding: const EdgeInsets.only(top: 12, bottom: 8)),
          child: child!,
        ),
      ),
    ),
  );
}
