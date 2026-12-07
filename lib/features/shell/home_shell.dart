import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/pressable.dart';
import '../exams/exams_screen.dart';
import '../heroes/heroes_screen.dart';
import '../papers/papers_screen.dart';
import '../profile/profile_screen.dart';
import '../upload/upload_flow_screen.dart';

enum HomeTab { papers, exams, heroes, profile }

class HomeShell extends StatefulWidget {
  final HomeTab initialTab;
  const HomeShell({super.key, this.initialTab = HomeTab.papers});

  /// Lets screens switch tabs or jump to a subject's papers.
  static HomeShellState of(BuildContext context) => context.findAncestorStateOfType<HomeShellState>()!;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  late HomeTab _tab = widget.initialTab;

  /// A subject another screen asked the Papers tab to open.
  final openSubject = ValueNotifier<String?>(null);

  void goTo(HomeTab tab) => setState(() => _tab = tab);

  void showSubject(String subject) {
    openSubject.value = subject;
    goTo(HomeTab.papers);
  }

  void openUpload() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UploadFlowScreen()));

  @override
  void dispose() {
    openSubject.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = {
      HomeTab.papers: PapersScreen(openSubject: openSubject),
      HomeTab.exams: const ExamsScreen(),
      HomeTab.heroes: const HeroesScreen(),
      HomeTab.profile: const ProfileScreen(),
    };
    return Scaffold(
      body: Stack(
        children: [
          for (final e in pages.entries)
            // Every tab stays alive (keeps scroll and search state); the
            // active one fades and settles into place.
            IgnorePointer(
              ignoring: e.key != _tab,
              child: TickerMode(
                enabled: e.key == _tab,
                child: AnimatedOpacity(
                  opacity: e.key == _tab ? 1 : 0,
                  duration: AppMotion.medium,
                  curve: AppMotion.standard,
                  child: AnimatedScale(
                    scale: e.key == _tab ? 1 : 0.985,
                    duration: AppMotion.medium,
                    curve: AppMotion.standard,
                    child: ExcludeSemantics(excluding: e.key != _tab, child: e.value),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _NavBar(current: _tab, onTap: goTo, onUpload: openUpload),
    );
  }
}

class _NavBar extends StatelessWidget {
  final HomeTab current;
  final ValueChanged<HomeTab> onTap;
  final VoidCallback onUpload;
  const _NavBar({required this.current, required this.onTap, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(10, 8, 10, bottom > 0 ? bottom : 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.gray200)),
      ),
      child: Row(
        children: [
          _item(HomeTab.papers, 'Papers', PhosphorIconsRegular.files, PhosphorIconsFill.files),
          _item(HomeTab.exams, 'Exams', PhosphorIconsRegular.calendarDots, PhosphorIconsFill.calendarDots),
          Expanded(
            // heightFactor 1: don't stretch the bar to the full screen height.
            child: Center(
              heightFactor: 1,
              child: Pressable(
                onTap: onUpload,
                pressedScale: 0.88,
                semanticLabel: 'Upload a paper',
                child: Container(
                  width: 58,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: AppGradients.brand,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppShadows.brandGlow,
                  ),
                  child: const Icon(PhosphorIconsBold.plus, color: AppColors.white, size: 24),
                ),
              ),
            ),
          ),
          _item(HomeTab.heroes, 'Heroes', PhosphorIconsRegular.trophy, PhosphorIconsFill.trophy),
          _item(HomeTab.profile, 'Profile', PhosphorIconsRegular.userCircle, PhosphorIconsFill.userCircle),
        ],
      ),
    );
  }

  Widget _item(HomeTab tab, String label, IconData icon, IconData activeIcon) {
    final active = tab == current;
    return Expanded(
      child: Pressable(
        onTap: () => onTap(tab),
        pressedScale: 0.9,
        semanticLabel: label,
        child: SizedBox(
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.medium,
                curve: AppMotion.emphasized,
                width: active ? 52 : 32,
                height: 30,
                decoration: BoxDecoration(
                  gradient: active ? AppGradients.brandSoft : null,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    active ? activeIcon : icon,
                    key: ValueKey(active),
                    size: 22,
                    color: active ? AppColors.purple : AppColors.gray600,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: AppMotion.fast,
                style: AppText.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.purple : AppColors.gray600,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
