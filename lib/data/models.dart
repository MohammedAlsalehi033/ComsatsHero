import 'dart:typed_data';

enum PaperStatus { pending, verified, rejected }

class Paper {
  final String id;
  final String subject;
  final String year;
  final String type;
  final String uploaderId; // the uploader's email (users collection id)
  final String? uploaderName;
  final DateTime uploadedAt;
  final String downloadUrl;
  final String filePath;
  final PaperStatus status;
  final String? rejectReason;

  const Paper({
    required this.id,
    required this.subject,
    required this.year,
    required this.type,
    required this.uploaderId,
    this.uploaderName,
    required this.uploadedAt,
    required this.downloadUrl,
    this.filePath = '',
    required this.status,
    this.rejectReason,
  });

  bool get isVerified => status == PaperStatus.verified;

  Paper copyWith({String? subject, String? year, String? type, PaperStatus? status, String? rejectReason}) => Paper(
        id: id,
        subject: subject ?? this.subject,
        year: year ?? this.year,
        type: type ?? this.type,
        uploaderId: uploaderId,
        uploaderName: uploaderName,
        uploadedAt: uploadedAt,
        downloadUrl: downloadUrl,
        filePath: filePath,
        status: status ?? this.status,
        rejectReason: rejectReason ?? this.rejectReason,
      );
}

class AppUser {
  final String id; // email
  final String displayName;
  final String email;
  final String? photoUrl;
  final String? rollNumber;
  final int saves; // verified contributions ("rank" in Firestore)
  final bool blocked;

  const AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.rollNumber,
    this.saves = 0,
    this.blocked = false,
  });

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  String get firstName => displayName.trim().split(RegExp(r'\s+')).first;

  /// "FA22-BSE-053" → "BSE · FA22"
  String? get programLabel {
    final m = RegExp(r'^(SP|FA)(\d{2})-([A-Z0-9]{3})').firstMatch(rollNumber ?? '');
    if (m == null) return null;
    return '${m.group(3)} · ${m.group(1)}${m.group(2)}';
  }
}

extension on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}

class LeaderboardEntry {
  final AppUser user;
  final int position;
  const LeaderboardEntry(this.user, this.position);
}

class ExamEntry {
  final String course;
  final String dateText;
  final String timeText;
  final String room;
  final DateTime? date; // parsed when the source format is recognised

  const ExamEntry({
    required this.course,
    required this.dateText,
    required this.timeText,
    required this.room,
    this.date,
  });
}

class ExamTimetable {
  final String section;
  final List<ExamEntry> exams;
  final DateTime? updatedAt;
  const ExamTimetable({required this.section, required this.exams, this.updatedAt});
}

/// Lists that admins maintain in Firestore (generals collection).
class Catalog {
  final List<String> subjects;
  final List<String> years;
  final List<String> types;
  final List<String> news;
  const Catalog({required this.subjects, required this.years, required this.types, required this.news});
}

/// A page picked for upload: a scanned/photographed image or a PDF.
class PickedPage {
  final String name;
  final String? path; // on device
  final Uint8List? bytes; // when available (web, or for thumbnails)
  final int sizeBytes;
  final bool isPdf;

  const PickedPage({required this.name, this.path, this.bytes, required this.sizeBytes, this.isPdf = false});
}

/// Hero levels: the app's little game. Thresholds are in verified saves.
class HeroLevel {
  final String name;
  final int min;
  final int? next;
  const HeroLevel(this.name, this.min, this.next);

  static const levels = [
    HeroLevel('Rookie', 0, 3),
    HeroLevel('Sidekick', 3, 10),
    HeroLevel('Hero', 10, 25),
    HeroLevel('Legend', 25, null),
  ];

  static HeroLevel of(int saves) => levels.lastWhere((l) => saves >= l.min);

  /// 0..1 progress toward the next level.
  double progress(int saves) => next == null ? 1 : ((saves - min) / (next! - min)).clamp(0, 1).toDouble();
}
