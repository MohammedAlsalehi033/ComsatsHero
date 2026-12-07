import 'models.dart';

/// Turns one row of the uploaded timetable into an [ExamEntry].
///
/// The course name is stored in the "Faculty Member" column, wrapped like
/// `['Course Name']`, so the wrapper is stripped here (the old screen did the
/// same with substring math).
ExamEntry examFromRow(Map<String, dynamic> row) {
  final dateText = (row['Date'] ?? '').toString().trim();
  return ExamEntry(
    course: cleanCourseName((row['Faculty Member'] ?? '').toString()),
    dateText: dateText,
    timeText: (row['Time'] ?? '').toString().trim(),
    room: (row['Room #'] ?? '').toString().trim(),
    date: parseExamDate(dateText),
  );
}

String cleanCourseName(String raw) {
  var s = raw.trim();
  if (s == 'A Pre') return 'Pre Calculus';
  s = s.replaceAll(RegExp(r"""^[\[\('"\s]+|[\]\)'"\s]+$"""), '');
  return s.isEmpty ? 'Unknown course' : s;
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

/// Understands the common ways a date is written in timetables:
/// 2025-12-15, 15/12/2025, 15-12-25, 15-Dec-2025, Monday 15 December 2025,
/// Dec 15, 2025. Returns null when it can't tell.
DateTime? parseExamDate(String text) {
  final t = text.toLowerCase();
  Match? m = RegExp(r'(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(t);
  if (m != null) return _safe(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));

  m = RegExp(r'(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2,4})').firstMatch(t);
  if (m != null) return _safe(_year(m[3]!), int.parse(m[2]!), int.parse(m[1]!));

  m = RegExp(r'(\d{1,2})(?:st|nd|rd|th)?[\s\-]+([a-z]{3})[a-z]*[\s\-,]+(\d{2,4})').firstMatch(t);
  if (m != null && _months.containsKey(m[2])) return _safe(_year(m[3]!), _months[m[2]]!, int.parse(m[1]!));

  m = RegExp(r'([a-z]{3})[a-z]*[\s\-]+(\d{1,2})(?:st|nd|rd|th)?[\s\-,]+(\d{2,4})').firstMatch(t);
  if (m != null && _months.containsKey(m[1])) return _safe(_year(m[3]!), _months[m[1]]!, int.parse(m[2]!));
  return null;
}

int _year(String y) => y.length == 2 ? 2000 + int.parse(y) : int.parse(y);

DateTime? _safe(int y, int mo, int d) {
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  return DateTime(y, mo, d);
}

/// Dated exams in order first, undated ones after (in their original order).
List<ExamEntry> sortExams(List<ExamEntry> exams) {
  final dated = exams.where((e) => e.date != null).toList()..sort((a, b) => a.date!.compareTo(b.date!));
  return [...dated, ...exams.where((e) => e.date == null)];
}
