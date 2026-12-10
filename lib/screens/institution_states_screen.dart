import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../utils/app_utils.dart';

class InstitutionStatsScreen extends StatelessWidget {
  final String institution;
  final String monthLabel;
  final List<Lesson> lessons;

  const InstitutionStatsScreen({
    super.key,
    required this.institution,
    required this.monthLabel,
    required this.lessons,
  });

  double get _totalAmount => lessons.fold(0.0, (s, l) => s + l.price);

  int get _totalMinutes =>
      lessons.fold(0, (s, l) => s + (l.durationMinutes ?? 0));

  List<ClassStat> get _statsByClass {
    final map = <String, ClassStat>{};
    for (final l in lessons) {
      final key = l.className.trim().isEmpty ? 'غير محدد' : l.className.trim();
      final stat = map.putIfAbsent(key, () => ClassStat(key));
      stat.count += 1;
      stat.amount += l.price;
      final dur = l.durationMinutes;
      if (dur != null) {
        stat.minutes += dur;
      } else {
        stat.unparsedTimeLessons += 1;
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  Widget _summaryMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: ink, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: ink,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final classStats = _statsByClass;
    final instTotal = _totalAmount;

    return Scaffold(
      appBar: AppBar(title: Text('إحصائيات $institution')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            monthLabel,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryMetric(
                  'عدد الحصص',
                  '${lessons.length}',
                  Icons.class_outlined,
                ),
                _summaryMetric(
                  'إجمالي الوقت',
                  fmtDuration(_totalMinutes),
                  Icons.schedule,
                ),
                _summaryMetric(
                  'إجمالي المبلغ',
                  fmt(instTotal),
                  Icons.payments_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'تفصيل حسب القسم',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (classStats.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('لا توجد بيانات لهذا الشهر.')),
            )
          else
            ...classStats.map((cs) {
              final share = instTotal > 0 ? (cs.amount / instTotal) * 100 : 0.0;
              final timeLabel = cs.minutes > 0
                  ? fmtDuration(cs.minutes)
                  : 'وقت غير محدد';
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'القسم: ${cs.className}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${fmt(cs.amount)} (${share.toStringAsFixed(0)}%)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            'الحصص: ${cs.count}',
                            style: const TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'الوقت: $timeLabel',
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            'سجل الحصص (الوقت • القسم • المبلغ)',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...lessons.map(
            (l) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 16, child: Text('${l.date.day}')),
              title: Text(l.className),
              subtitle: Text(
                'الوقت: ${l.start.isEmpty && l.end.isEmpty ? "غير محدد" : "${l.start} – ${l.end}"}',
              ),
              trailing: Text(
                fmt(l.price),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
