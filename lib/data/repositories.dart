import 'package:flutter/widgets.dart';

import 'models.dart';

/// Everything the UI needs from the backend. The real app uses the Firebase
/// implementations; the browser preview uses in-memory sample data.
abstract class AuthRepository {
  AppUser? get currentUser;

  /// Signs in with Google. Returns null if the person cancelled.
  /// [isNewUser] is true when the user record was just created.
  Future<({AppUser user, bool isNewUser})?> signInWithGoogle();
  Future<void> signOut();
  Future<AppUser?> refreshCurrentUser();
  Future<void> saveRollNumber(String rollNumber);
  Future<bool> isAdmin();
}

abstract class CatalogRepository {
  Future<Catalog> load();
}

abstract class PapersRepository {
  /// Verified papers for a subject; year/type are filtered on the device.
  Stream<List<Paper>> verifiedPapers(String subject);
  Stream<List<Paper>> recentlyVerified({int limit = 5});
  Stream<List<Paper>> myUploads(String userId);
  Stream<List<Paper>> reviewQueue();
  Future<List<Paper>> similarPapers(Paper paper);

  Future<void> upload({
    required List<PickedPage> pages,
    required String subject,
    required String year,
    required String type,
  });

  Future<void> verify(Paper paper);
  Future<void> reject(Paper paper, String reason);
  Future<void> updateDetails(Paper paper, {required String subject, required String year, required String type});
  Future<void> blockUploader(Paper paper);
  Future<void> report(Paper paper, String reason);
}

abstract class LeaderboardRepository {
  Stream<List<LeaderboardEntry>> top({int limit = 10});

  /// The user's position among everyone (1-based), even outside the top list.
  Future<int> positionOf(AppUser user);
}

abstract class ExamsRepository {
  Future<List<String>> sections();
  Stream<ExamTimetable> timetable(String section);
}

/// Device features: picking files, scanning, opening and sharing links,
/// remembering small preferences.
abstract class DeviceServices {
  Future<List<PickedPage>> scanPages();
  Future<List<PickedPage>> pickFiles();
  Widget thumbnail(PickedPage page);
  Future<void> openUrl(String url);
  Future<void> share(String text);
  Future<String?> readPref(String key);
  Future<void> writePref(String key, String value);
}

/// All repositories, provided once at the top of the widget tree.
class AppServices {
  final AuthRepository auth;
  final CatalogRepository catalog;
  final PapersRepository papers;
  final LeaderboardRepository leaderboard;
  final ExamsRepository exams;
  final DeviceServices device;

  /// Builds the PDF viewer for a paper (real network PDF or a preview mock).
  final Widget Function(Paper paper) pdfViewer;

  const AppServices({
    required this.auth,
    required this.catalog,
    required this.papers,
    required this.leaderboard,
    required this.exams,
    required this.device,
    required this.pdfViewer,
  });

  static AppServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ServicesScope>()!.services;

  Widget provide(Widget child) => _ServicesScope(services: this, child: child);
}

class _ServicesScope extends InheritedWidget {
  final AppServices services;
  const _ServicesScope({required this.services, required super.child});

  @override
  bool updateShouldNotify(_ServicesScope oldWidget) => services != oldWidget.services;
}

extension ServicesX on BuildContext {
  AppServices get services => AppServices.of(this);
}
