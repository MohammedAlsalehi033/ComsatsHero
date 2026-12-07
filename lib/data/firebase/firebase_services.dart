import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_compressor/pdf_compressor.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_icons.dart';
import '../exam_parsing.dart';
import '../models.dart';
import '../repositories.dart';

final _db = FirebaseFirestore.instance;
CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
CollectionReference<Map<String, dynamic>> get _papers => _db.collection('papers');

AppServices buildFirebaseServices() => AppServices(
      auth: FirebaseAuthRepository(),
      catalog: FirebaseCatalogRepository(),
      papers: FirebasePapersRepository(),
      leaderboard: FirebaseLeaderboardRepository(),
      exams: FirebaseExamsRepository(),
      device: NativeDeviceServices(),
      pdfViewer: (paper) => SfPdfViewer.network(paper.downloadUrl),
    );

// ---------------------------------------------------------------- mapping

AppUser _userFrom(String id, Map<String, dynamic> d, {String? photoUrl}) => AppUser(
      id: id,
      displayName: (d['displayName'] as String?) ?? id,
      email: (d['email'] as String?) ?? id,
      rollNumber: d['rollNumber'] as String?,
      saves: (d['rank'] as num?)?.toInt() ?? 0,
      blocked: d['blocked'] == true,
      photoUrl: photoUrl,
    );

PaperStatus _statusOf(Map<String, dynamic> d) {
  switch (d['status']) {
    case 'rejected':
      return PaperStatus.rejected;
    case 'verified':
      return PaperStatus.verified;
  }
  // Papers uploaded before the status field existed.
  return d['verified'] == true ? PaperStatus.verified : PaperStatus.pending;
}

Paper _paperFrom(DocumentSnapshot<Map<String, dynamic>> doc) {
  final d = doc.data() ?? const {};
  return Paper(
    id: doc.id,
    subject: (d['subject'] ?? '').toString(),
    year: (d['year'] ?? '').toString(),
    type: (d['type'] ?? '').toString(),
    uploaderId: (d['userId'] ?? '').toString(),
    uploaderName: d['uploaderName'] as String?,
    uploadedAt: (d['uploadDate'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    downloadUrl: (d['downloadURL'] ?? '').toString(),
    filePath: (d['filePath'] ?? '').toString(),
    status: _statusOf(d),
    rejectReason: d['rejectReason'] as String?,
  );
}

List<Paper> _newestFirst(Iterable<Paper> papers) =>
    papers.toList()..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

// ---------------------------------------------------------------- auth

class FirebaseAuthRepository implements AuthRepository {
  AppUser? _current;

  @override
  AppUser? get currentUser {
    final u = fb.FirebaseAuth.instance.currentUser;
    if (u == null) return null;
    return _current ??
        AppUser(id: u.email!, displayName: u.displayName ?? u.email!, email: u.email!, photoUrl: u.photoURL);
  }

  @override
  Future<AppUser?> refreshCurrentUser() async {
    final u = fb.FirebaseAuth.instance.currentUser;
    if (u == null) return _current = null;
    final doc = await _users.doc(u.email).get();
    _current = doc.exists
        ? _userFrom(doc.id, doc.data()!, photoUrl: u.photoURL)
        : AppUser(id: u.email!, displayName: u.displayName ?? u.email!, email: u.email!, photoUrl: u.photoURL);
    return _current;
  }

  @override
  Future<({AppUser user, bool isNewUser})?> signInWithGoogle() async {
    final account = await GoogleSignIn().signIn();
    if (account == null) return null; // cancelled
    final auth = await account.authentication;
    final cred = await fb.FirebaseAuth.instance.signInWithCredential(
      fb.GoogleAuthProvider.credential(accessToken: auth.accessToken, idToken: auth.idToken),
    );
    final user = cred.user!;
    final ref = _users.doc(user.email);
    final existing = await ref.get();
    final isNew = !existing.exists;
    if (isNew) {
      await ref.set({
        'displayName': user.displayName ?? user.email,
        'email': user.email,
        'rank': 0,
        'blocked': false,
      });
    }
    final appUser = await refreshCurrentUser();
    return (user: appUser!, isNewUser: isNew);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await GoogleSignIn().signOut();
    await fb.FirebaseAuth.instance.signOut();
  }

  @override
  Future<void> saveRollNumber(String rollNumber) async {
    final email = fb.FirebaseAuth.instance.currentUser!.email!;
    await _users.doc(email).update({'rollNumber': rollNumber});
    await refreshCurrentUser();
  }

  @override
  Future<bool> isAdmin() async {
    final email = fb.FirebaseAuth.instance.currentUser?.email;
    if (email == null) return false;
    return (await _db.collection('admins').doc(email).get()).exists;
  }
}

// ---------------------------------------------------------------- catalog

class FirebaseCatalogRepository implements CatalogRepository {
  Future<List<String>> _list(String doc, String field) async {
    final snap = await _db.collection('generals').doc(doc).get();
    final raw = snap.data()?[field] as List<dynamic>?;
    return raw?.map((e) => e.toString()).toList() ?? [];
  }

  @override
  Future<Catalog> load() async {
    final results = await Future.wait([
      _list('subjects', 'subjects'),
      _list('years', 'years'),
      _list('types', 'types'),
      _list('news', 'news'),
    ]);
    return Catalog(
      subjects: results[0]..sort(),
      years: results[1]..sort((a, b) => b.compareTo(a)),
      types: results[2],
      news: results[3],
    );
  }
}

// ---------------------------------------------------------------- papers

class FirebasePapersRepository implements PapersRepository {
  @override
  Stream<List<Paper>> verifiedPapers(String subject) => _papers
      .where('subject', isEqualTo: subject)
      .where('verified', isEqualTo: true)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(_paperFrom)));

  @override
  Stream<List<Paper>> recentlyVerified({int limit = 5}) => _papers
      .where('verified', isEqualTo: true)
      .orderBy('uploadDate', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(_paperFrom).toList());

  @override
  Stream<List<Paper>> myUploads(String userId) => _papers
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(_paperFrom)));

  @override
  Stream<List<Paper>> reviewQueue() => _papers
      .where('verified', isEqualTo: false)
      .orderBy('uploadDate', descending: false) // oldest first: fair queue
      .snapshots()
      .map((s) => s.docs.map(_paperFrom).where((p) => p.status == PaperStatus.pending).toList());

  @override
  Future<List<Paper>> similarPapers(Paper paper) async {
    final s = await _papers
        .where('subject', isEqualTo: paper.subject)
        .where('type', isEqualTo: paper.type)
        .where('year', isEqualTo: paper.year)
        .get();
    return s.docs.map(_paperFrom).where((p) => p.id != paper.id && p.status != PaperStatus.rejected).toList();
  }

  @override
  Future<void> upload({
    required List<PickedPage> pages,
    required String subject,
    required String year,
    required String type,
  }) async {
    final authUser = fb.FirebaseAuth.instance.currentUser!;
    final email = authUser.email!;
    final userDoc = await _users.doc(email).get();
    if (userDoc.data()?['blocked'] == true) {
      throw const UploadBlockedException();
    }

    final File file;
    if (pages.length == 1 && pages.first.isPdf) {
      file = File(pages.first.path!);
    } else {
      file = await _combineToCompressedPdf(pages);
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
    final ref = FirebaseStorage.instance.ref('uploads/$email/papers/$fileName');
    final task = await ref.putFile(file);
    final url = await task.ref.getDownloadURL();

    await _papers.add({
      'year': year,
      'subject': subject,
      'type': type,
      'uploadDate': Timestamp.now(),
      'userId': email,
      'uploaderName': authUser.displayName,
      'filePath': ref.fullPath,
      'downloadURL': url,
      'verified': false,
      'status': 'pending',
    });
  }

  Future<File> _combineToCompressedPdf(List<PickedPage> pages) async {
    final doc = pw.Document();
    for (final page in pages) {
      final bytes = page.bytes ?? await File(page.path!).readAsBytes();
      final image = pw.MemoryImage(bytes);
      doc.addPage(pw.Page(build: (_) => pw.Center(child: pw.Image(image))));
    }
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final combined = File('${dir.path}/${stamp}_combined.pdf');
    await combined.writeAsBytes(await doc.save());
    final compressedPath = '${dir.path}/${stamp}_paper.pdf';
    await PdfCompressor.compressPdfFile(combined.path, compressedPath, CompressQuality.HIGH);
    return File(compressedPath);
  }

  /// Marks verified and gives the uploader +1, exactly once.
  @override
  Future<void> verify(Paper paper) => _db.runTransaction((tx) async {
        final ref = _papers.doc(paper.id);
        final fresh = await tx.get(ref);
        final d = fresh.data();
        if (d == null || _statusOf(d) == PaperStatus.verified) return;
        final userRef = _users.doc(d['userId'] as String);
        final userSnap = await tx.get(userRef);
        tx.update(ref, {'verified': true, 'status': 'verified'});
        if (userSnap.exists) tx.update(userRef, {'rank': FieldValue.increment(1)});
      });

  /// Keeps the record (so the uploader sees the reason) but removes the file.
  /// Rejecting a paper that was verified takes its point back.
  @override
  Future<void> reject(Paper paper, String reason) async {
    final wasVerified = await _db.runTransaction<bool>((tx) async {
      final ref = _papers.doc(paper.id);
      final d = (await tx.get(ref)).data();
      if (d == null) return false;
      final verified = _statusOf(d) == PaperStatus.verified;
      tx.update(ref, {'verified': false, 'status': 'rejected', 'rejectReason': reason});
      return verified;
    });
    if (wasVerified) await _decreaseSaves(paper.uploaderId);
    await _deleteFile(paper.filePath);
  }

  @override
  Future<void> updateDetails(Paper paper, {required String subject, required String year, required String type}) =>
      _papers.doc(paper.id).update({'subject': subject, 'year': year, 'type': type});

  @override
  Future<void> blockUploader(Paper paper) async {
    await _users.doc(paper.uploaderId).update({'blocked': true, 'rank': 0});
    await _papers.doc(paper.id).delete();
    await _deleteFile(paper.filePath);
  }

  @override
  Future<void> report(Paper paper, String reason) => _db.collection('reports').add({
        'paperId': paper.id,
        'reason': reason,
        'reportedBy': fb.FirebaseAuth.instance.currentUser?.email,
        'createdAt': Timestamp.now(),
      });

  Future<void> _decreaseSaves(String userId) => _db.runTransaction((tx) async {
        final ref = _users.doc(userId);
        final snap = await tx.get(ref);
        if (!snap.exists) return;
        final current = (snap.data()!['rank'] as num?)?.toInt() ?? 0;
        tx.update(ref, {'rank': current > 0 ? current - 1 : 0});
      });

  Future<void> _deleteFile(String path) async {
    if (path.isEmpty) return;
    try {
      await FirebaseStorage.instance.ref(path).delete();
    } catch (e) {
      debugPrint('Could not delete $path: $e');
    }
  }
}

class UploadBlockedException implements Exception {
  const UploadBlockedException();
  @override
  String toString() => 'Uploading is turned off for your account. Contact an admin if this is a mistake.';
}

// ---------------------------------------------------------------- leaderboard

class FirebaseLeaderboardRepository implements LeaderboardRepository {
  @override
  Stream<List<LeaderboardEntry>> top({int limit = 10}) => _users
      .orderBy('rank', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => [
            for (var i = 0; i < s.docs.length; i++) LeaderboardEntry(_userFrom(s.docs[i].id, s.docs[i].data()), i + 1),
          ]);

  @override
  Future<int> positionOf(AppUser user) async {
    final ahead = await _users.where('rank', isGreaterThan: user.saves).count().get();
    return (ahead.count ?? 0) + 1;
  }
}

// ---------------------------------------------------------------- exams

class FirebaseExamsRepository implements ExamsRepository {
  @override
  Future<List<String>> sections() async {
    final s = await _db.collection('exam_timings').get();
    return s.docs.map((d) => d.id).toList()..sort();
  }

  @override
  Stream<ExamTimetable> timetable(String section) async* {
    final updated = await _db.collection('generals').doc('examsTimingUpdateTime').get();
    final updatedAt = (updated.data()?['lastUpdated'] as Timestamp?)?.toDate();
    yield* _db.collection('exam_timings').doc(section).snapshots().map((doc) {
      final raw = (doc.data()?['exam_data'] as List<dynamic>?) ?? const [];
      final exams = raw.whereType<Map>().map((m) => examFromRow(Map<String, dynamic>.from(m))).toList();
      return ExamTimetable(section: section, exams: sortExams(exams), updatedAt: updatedAt);
    });
  }
}

// ---------------------------------------------------------------- device

class NativeDeviceServices implements DeviceServices {
  @override
  Future<List<PickedPage>> scanPages() async {
    final paths = await CunningDocumentScanner.getPictures() ?? const [];
    return [for (final path in paths) await _page(path)];
  }

  @override
  Future<List<PickedPage>> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    );
    if (result == null) return const [];
    return [for (final f in result.files) if (f.path != null) await _page(f.path!)];
  }

  Future<PickedPage> _page(String path) async {
    final file = File(path);
    return PickedPage(
      name: p.basename(path),
      path: path,
      sizeBytes: await file.length(),
      isPdf: p.extension(path).toLowerCase() == '.pdf',
    );
  }

  @override
  Widget thumbnail(PickedPage page) {
    if (page.isPdf || page.path == null) {
      return const ColoredBox(color: Color(0xFFF0EFF5), child: Center(child: AppIcon(AppIcons.fileText)));
    }
    return Image.file(File(page.path!), fit: BoxFit.cover, cacheWidth: 300);
  }

  @override
  Future<void> openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<String?> readPref(String key) async => (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> writePref(String key, String value) async =>
      (await SharedPreferences.getInstance()).setString(key, value);
}
