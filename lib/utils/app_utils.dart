import 'package:flutter/material.dart';

const ink = Color(0xFF1F3A93);
const soft = Color(0xFFE8EBF3);

const months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String formatMonthLabel(DateTime date) =>
    '${months[date.month - 1]} ${date.year}';

String fmt(double n) =>
    n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2);

String fmtDuration(int totalMinutes) {
  if (totalMinutes <= 0) return '0 د';
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h > 0 && m > 0) return '$h س و $m د';
  if (h > 0) return '$h س';
  return '$m د';
}
