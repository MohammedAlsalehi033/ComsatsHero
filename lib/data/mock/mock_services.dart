import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../models.dart';
import '../repositories.dart';

/// In-memory sample data for the browser preview. Nothing leaves the page.
AppServices buildMockServices({bool signedIn = false}) {
  final store = _Store();
  return AppServices(
    auth: _MockAuth(store).._signedIn = signedIn,
    catalog: _MockCatalog(),
    papers: _MockPapers(store),
    leaderboard: _MockLeaderboard(store),
    exams: _MockExams(),
    device: _MockDevice(),
    pdfViewer: (paper) => _MockPdf(paper: paper),
  );
}

const _latency = Duration(milliseconds: 650); // long enough to see skeletons

const _subjects = [
  'Artificial Intelligence', 'Calculus and Analytic Geometry', 'Communication Skills', 'Computer Networks',
  'Computer Organization & Assembly Language', 'Data Structures and Algorithms', 'Database Systems',
  'Digital Image Processing', 'Discrete Structures', 'Financial Accounting', 'Human Computer Interaction',
  'Introduction to ICT', 'Linear Algebra', 'Machine Learning', 'Mobile Application Development',
  'Object Oriented Programming', 'Principles of Operating Systems', 'Programming Fundamentals',
  'Software Design and Architecture', 'Software Requirement Engineering', 'Statistics and Probability Theory',
  'Web Technologies',
];

class _Store {
  final _changes = StreamController<void>.broadcast();
  void changed() => _changes.add(null);

  Stream<T> watch<T>(T Function() read) async* {
    await Future<void>.delayed(_latency);
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  AppUser me = const AppUser(
    id: 'ayesha@example.com',
    displayName: 'Ayesha Khan',
    email: 'ayesha@example.com',
    rollNumber: 'FA22-BSE-053',
    saves: 4,
  );

  final users = <AppUser>[
    const AppUser(id: 'h', displayName: 'Hamza Rafiq', email: 'h', rollNumber: 'FA22-BSE-017', saves: 43),
    const AppUser(id: 'z', displayName: 'Zainab Fatima', email: 'z', rollNumber: 'SP23-BCS-004', saves: 21),
    const AppUser(id: 'b', displayName: 'Bilal Ahmed', email: 'b', rollNumber: 'FA22-BSE-031', saves: 19),
    const AppUser(id: 's', displayName: 'Sana Malik', email: 's', rollNumber: 'FA23-BAI-027', saves: 15),
    const AppUser(id: 'u', displayName: 'Usman Tariq', email: 'u', rollNumber: 'SP22-BSE-044', saves: 14),
    const AppUser(id: 'a', displayName: 'Ali Haider', email: 'a', rollNumber: 'FA22-BCS-009', saves: 12),
    const AppUser(id: 'm', displayName: 'Mahnoor Iqbal', email: 'm', rollNumber: 'SP23-BBA-012', saves: 10),
    const AppUser(id: 'f', displayName: 'Fahad Nawaz', email: 'f', rollNumber: 'FA21-BEE-020', saves: 9),
    const AppUser(id: 'r', displayName: 'Hira Saleem', email: 'r', rollNumber: 'FA23-BSE-002', saves: 8),
    const AppUser(id: 'o', displayName: 'Omer Khan', email: 'o', rollNumber: 'SP24-BCS-011', saves: 7),
    const AppUser(id: 'x1', displayName: 'Daniyal Shah', email: 'x1', saves: 6),
    const AppUser(id: 'x2', displayName: 'Areeba Noor', email: 'x2', saves: 5),
  ];

  late final papers = <Paper>[
    _p('1', 'Data Structures and Algorithms', '2024', 'Final', 'h', 'Hamza Rafiq', 3),
    _p('2', 'Data Structures and Algorithms', '2024', 'Mid', 'ayesha@example.com', 'Ayesha Khan', 40),
    _p('3', 'Data Structures and Algorithms', '2023', 'Final', 'b', 'Bilal Ahmed', 300),
    _p('4', 'Data Structures and Algorithms', '2022', 'Quiz', 's', 'Sana Malik', 500),
    _p('5', 'Linear Algebra', '2024', 'Mid', 'ayesha@example.com', 'Ayesha Khan', 5),
    _p('6', 'Linear Algebra', '2023', 'Final', 'h', 'Hamza Rafiq', 200),
    _p('7', 'Database Systems', '2024', 'Final', 'z', 'Zainab Fatima', 1),
    _p('8', 'Database Systems', '2023', 'Mid', 'u', 'Usman Tariq', 260),
    _p('9', 'Computer Networks', '2023', 'Mid', 'a', 'Ali Haider', 120),
    _p('10', 'Computer Networks', '2024', 'Final', 'ayesha@example.com', 'Ayesha Khan', 90),
    _p('11', 'Software Design and Architecture', '2024', 'Mid', 'o', 'Omer Khan', 2),
    _p('12', 'Object Oriented Programming', '2024', 'Final', 'h', 'Hamza Rafiq', 30),
    _p('13', 'Machine Learning', '2025', 'Mid', 'z', 'Zainab Fatima', 7),
    _p('14', 'Database Systems', '2023', 'Quiz', 'ayesha@example.com', 'Ayesha Khan', 8,
        status: PaperStatus.rejected, reason: 'Pages are blurry. Please rescan in good light.'),
    // Waiting for review
    _p('20', 'Data Structures and Algorithms', '2024', 'Final', 'ayesha@example.com', 'Ayesha Khan', 0,
        status: PaperStatus.pending, hours: 2),
    _p('21', 'Software Design and Architecture', '2025', 'Mid', 'o', 'Omer Khan', 0,
        status: PaperStatus.pending, hours: 5),
    _p('22', 'Linear Algebra', '2025', 'Quiz', 'x1', 'Daniyal Shah', 1, status: PaperStatus.pending),
    _p('23', 'Digital Image Processing', '2023', 'Final', 's', 'Sana Malik', 2, status: PaperStatus.pending),
  ];

  Paper _p(String id, String subject, String year, String type, String uid, String name, int daysAgo,
          {PaperStatus status = PaperStatus.verified, String? reason, int hours = 0}) =>
      Paper(
        id: id,
        subject: subject,
        year: year,
        type: type,
        uploaderId: uid,
        uploaderName: name,
        uploadedAt: DateTime.now().subtract(Duration(days: daysAgo, hours: hours)),
        downloadUrl: '',
        status: status,
        rejectReason: reason,
      );

  List<AppUser> get everyone => [...users, me]..sort((a, b) => b.saves.compareTo(a.saves));
}

class _MockAuth implements AuthRepository {
  final _Store s;
  bool _signedIn = false;
  _MockAuth(this.s);

  @override
  AppUser? get currentUser => _signedIn ? s.me : null;

  @override
  Future<({AppUser user, bool isNewUser})?> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    _signedIn = true;
    return (user: s.me, isNewUser: true); // show onboarding in the preview
  }

  @override
  Future<void> signOut() async => _signedIn = false;

  @override
  Future<AppUser?> refreshCurrentUser() async => currentUser;

  @override
  Future<void> saveRollNumber(String rollNumber) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    s.me = AppUser(
        id: s.me.id, displayName: s.me.displayName, email: s.me.email, rollNumber: rollNumber, saves: s.me.saves);
    s.changed();
  }

  @override
  Future<bool> isAdmin() async => true; // so the preview shows admin screens
}

class _MockCatalog implements CatalogRepository {
  @override
  Future<Catalog> load() async {
    await Future<void>.delayed(_latency);
    return const Catalog(
      subjects: _subjects,
      years: ['2025', '2024', '2023', '2022', '2021'],
      types: ['Mid', 'Final', 'Quiz', 'Sessional'],
      news: ['Final exam timetable is out. Check your section’s dates and rooms.'],
    );
  }
}

class _MockPapers implements PapersRepository {
  final _Store s;
  _MockPapers(this.s);

  List<Paper> _sorted(Iterable<Paper> it) => it.toList()..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

  @override
  Stream<List<Paper>> verifiedPapers(String subject) =>
      s.watch(() => _sorted(s.papers.where((p) => p.subject == subject && p.isVerified)));

  @override
  Stream<List<Paper>> recentlyVerified({int limit = 5}) =>
      s.watch(() => _sorted(s.papers.where((p) => p.isVerified)).take(limit).toList());

  @override
  Stream<List<Paper>> myUploads(String userId) => s.watch(() => _sorted(s.papers.where((p) => p.uploaderId == userId)));

  @override
  Stream<List<Paper>> reviewQueue() => s.watch(() =>
      s.papers.where((p) => p.status == PaperStatus.pending).toList()..sort((a, b) => a.uploadedAt.compareTo(b.uploadedAt)));

  @override
  Future<List<Paper>> similarPapers(Paper paper) async {
    await Future<void>.delayed(_latency);
    return s.papers
        .where((p) => p.id != paper.id && p.subject == paper.subject && p.year == paper.year && p.type == paper.type)
        .where((p) => p.status != PaperStatus.rejected)
        .toList();
  }

  void _replace(Paper p) {
    final i = s.papers.indexWhere((x) => x.id == p.id);
    if (i >= 0) s.papers[i] = p;
    s.changed();
  }

  @override
  Future<void> upload({required List<PickedPage> pages, required String subject, required String year, required String type}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    s.papers.add(Paper(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      subject: subject,
      year: year,
      type: type,
      uploaderId: s.me.id,
      uploaderName: s.me.displayName,
      uploadedAt: DateTime.now(),
      downloadUrl: '',
      status: PaperStatus.pending,
    ));
    s.changed();
  }

  @override
  Future<void> verify(Paper paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _replace(paper.copyWith(status: PaperStatus.verified));
  }

  @override
  Future<void> reject(Paper paper, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _replace(paper.copyWith(status: PaperStatus.rejected, rejectReason: reason));
  }

  @override
  Future<void> updateDetails(Paper paper, {required String subject, required String year, required String type}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _replace(paper.copyWith(subject: subject, year: year, type: type));
  }

  @override
  Future<void> blockUploader(Paper paper) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    s.papers.removeWhere((p) => p.id == paper.id);
    s.changed();
  }

  @override
  Future<void> report(Paper paper, String reason) => Future<void>.delayed(const Duration(milliseconds: 400));
}

class _MockLeaderboard implements LeaderboardRepository {
  final _Store s;
  _MockLeaderboard(this.s);

  @override
  Stream<List<LeaderboardEntry>> top({int limit = 10}) => s.watch(() {
        final all = s.everyone.take(limit).toList();
        return [for (var i = 0; i < all.length; i++) LeaderboardEntry(all[i], i + 1)];
      });

  @override
  Future<int> positionOf(AppUser user) async => 23; // pretend there are many more students
}

class _MockExams implements ExamsRepository {
  @override
  Future<List<String>> sections() async {
    await Future<void>.delayed(_latency);
    return const ['BCS-3A', 'BSE-5A', 'BSE-5B'];
  }

  @override
  Stream<ExamTimetable> timetable(String section) async* {
    await Future<void>.delayed(_latency);
    final now = DateTime.now();
    DateTime d(int days) => DateTime(now.year, now.month, now.day).add(Duration(days: days));
    ExamEntry e(String course, int days, String time, String room) {
      final date = d(days);
      const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return ExamEntry(course: course, dateText: '${date.day} ${m[date.month - 1]} ${date.year}', timeText: time, room: room, date: date);
    }

    final data = {
      'BSE-5A': [
        e('Software Design and Architecture', 3, '9:00 AM – 12:00 PM', 'C-204'),
        e('Computer Networks', 5, '1:00 PM – 4:00 PM', 'A-11'),
        e('Database Systems', 7, '9:00 AM – 12:00 PM', 'C-108'),
        e('Statistics and Probability Theory', 11, '9:00 AM – 12:00 PM', 'B-02'),
      ],
      'BSE-5B': [
        e('Database Systems', 4, '9:00 AM – 12:00 PM', 'C-110'),
        e('Software Design and Architecture', 6, '1:00 PM – 4:00 PM', 'C-204'),
      ],
      'BCS-3A': [
        e('Data Structures and Algorithms', 1, '1:00 PM – 4:00 PM', 'B-14'),
        e('Linear Algebra', 4, '9:00 AM – 12:00 PM', 'A-03'),
      ],
    };
    yield ExamTimetable(section: section, exams: data[section] ?? const [], updatedAt: now.subtract(const Duration(days: 2)));
  }
}

class _MockDevice implements DeviceServices {
  final _prefs = <String, String>{};
  int _n = 0;

  List<PickedPage> _fake(int count) =>
      [for (var i = 0; i < count; i++) PickedPage(name: 'page_${++_n}.jpg', sizeBytes: 650 * 1024 + i * 90 * 1024)];

  @override
  Future<List<PickedPage>> scanPages() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _fake(3);
  }

  @override
  Future<List<PickedPage>> pickFiles() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _fake(2);
  }

  @override
  Widget thumbnail(PickedPage page) => const _FakePage(compact: true);

  @override
  Future<void> openUrl(String url) async {}

  @override
  Future<void> share(String text) async {}

  @override
  Future<String?> readPref(String key) async => _prefs[key];

  @override
  Future<void> writePref(String key, String value) async => _prefs[key] = value;
}

/// A drawn stand-in for a scanned exam page.
class _FakePage extends StatelessWidget {
  final bool compact;
  final String? heading;
  const _FakePage({this.compact = false, this.heading});

  @override
  Widget build(BuildContext context) {
    Widget line(double w) => FractionallySizedBox(
          widthFactor: w,
          alignment: Alignment.centerLeft,
          child: Container(
            height: compact ? 4 : 7,
            margin: EdgeInsets.only(bottom: compact ? 4 : 8),
            decoration: BoxDecoration(color: AppColors.gray200, borderRadius: BorderRadius.circular(3)),
          ),
        );
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(compact ? 8 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading != null) ...[
            Center(child: Text(heading!, style: AppText.subtitle, textAlign: TextAlign.center)),
            const SizedBox(height: 4),
            Center(child: Text('Time: 3 hours · Marks: 50', style: AppText.caption)),
            const SizedBox(height: 16),
          ],
          for (var q = 1; q <= (compact ? 3 : 5); q++) ...[
            if (!compact) Text('Q$q.', style: AppText.subtitle),
            if (!compact) const SizedBox(height: 6),
            line(0.95),
            line(0.8),
            line(0.6),
            SizedBox(height: compact ? 4 : 10),
          ],
        ],
      ),
    );
  }
}

class _MockPdf extends StatelessWidget {
  final Paper paper;
  const _MockPdf({required this.paper});

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.gray100,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => AspectRatio(
            aspectRatio: 0.72,
            child: DecoratedBox(
              decoration: const BoxDecoration(boxShadow: AppShadows.card),
              child: _FakePage(heading: i == 0 ? '${paper.type} Examination · ${paper.subject}' : null),
            ),
          ),
        ),
      );
}
