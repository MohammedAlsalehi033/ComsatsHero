import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/models.dart';
import 'data/repositories.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/shell/home_shell.dart';

class ComsatsHeroApp extends StatelessWidget {
  final AppServices services;

  /// Wraps the app (e.g. in a phone frame for the browser preview).
  final TransitionBuilder? frame;

  /// Overrides the first screen (used by the preview's ?screen= links).
  final Widget? home;

  const ComsatsHeroApp({super.key, required this.services, this.frame, this.home});

  @override
  Widget build(BuildContext context) {
    final cached = AppServices(
      auth: services.auth,
      catalog: _CachedCatalog(services.catalog),
      papers: services.papers,
      leaderboard: services.leaderboard,
      exams: services.exams,
      device: services.device,
      pdfViewer: services.pdfViewer,
    );
    return cached.provide(
      MaterialApp(
        title: 'Comsats Hero',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        builder: frame,
        home: home ?? (cached.auth.currentUser == null ? const SignInScreen() : const HomeShell()),
      ),
    );
  }
}

/// Loads the subject/year/type lists once per app run.
class _CachedCatalog implements CatalogRepository {
  final CatalogRepository inner;
  Future<Catalog>? _future;
  _CachedCatalog(this.inner);

  @override
  Future<Catalog> load() => _future ??= inner.load().catchError((Object e) {
        _future = null; // allow a retry after a failure
        throw e;
      });
}
