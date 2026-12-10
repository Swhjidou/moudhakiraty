class Lesson {
  final String id;
  DateTime date;
  String start;
  String end;
  String className;
  String institution;
  double price;

  Lesson({
    required this.id,
    required this.date,
    required this.start,
    required this.end,
    required this.className,
    required this.price,
    required this.institution,
  });

  int? get durationMinutes {
    final s = _parseTimeToMinutes(start.trim());
    final e = _parseTimeToMinutes(end.trim());
    if (s == null || e == null) return null;
    final diff = e - s;
    return diff > 0 ? diff : null;
  }

  static int? _parseTimeToMinutes(String raw) {
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll('،', ':').replaceAll(',', '.');

    if (normalized.contains(':')) {
      final parts = normalized.split(':');
      if (parts.length != 2) return null;
      final h = int.tryParse(parts[0].trim());
      final m = int.tryParse(parts[1].trim());
      if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
        return null;
      }
      return h * 60 + m;
    }

    final hoursFloat = double.tryParse(normalized);
    if (hoursFloat == null || hoursFloat < 0 || hoursFloat > 24) return null;
    return (hoursFloat * 60).round();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'd': date.toIso8601String(),
    's': start,
    'e': end,
    'c': className,
    'p': price,
    'i': institution,
  };

  factory Lesson.fromJson(Map<String, dynamic> j, String legacy) => Lesson(
    id:
        j['id'] as String? ??
        '${j['d']}_${j['c']}_${DateTime.now().microsecondsSinceEpoch}',
    date: DateTime.parse(j['d'] as String),
    start: (j['s'] as String?) ?? '',
    end: (j['e'] as String?) ?? '',
    className: (j['c'] as String?) ?? '',
    price: ((j['p'] as num?) ?? 0).toDouble(),
    institution: (j['i'] as String?) ?? legacy,
  );
}

class ClassStat {
  final String className;
  int count = 0;
  double amount = 0.0;
  int minutes = 0;
  int unparsedTimeLessons = 0;

  ClassStat(this.className);
}
