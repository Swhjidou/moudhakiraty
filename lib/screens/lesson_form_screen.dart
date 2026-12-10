import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../utils/app_utils.dart';

class LessonFormScreen extends StatefulWidget {
  final String institution;
  final DateTime currentMonth;
  final List<Lesson> existingLessons;
  final Lesson? edit;

  const LessonFormScreen({
    super.key,
    required this.institution,
    required this.currentMonth,
    required this.existingLessons,
    this.edit,
  });

  @override
  State<LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<LessonFormScreen> {
  late final TextEditingController _start;
  late final TextEditingController _end;
  late final TextEditingController _cls;
  late final TextEditingController _price;
  late DateTime _date;
  late bool _userEditedPrice;

  @override
  void initState() {
    super.initState();
    final edit = widget.edit;
    _start = TextEditingController(text: edit?.start ?? '');
    _end = TextEditingController(text: edit?.end ?? '');
    _cls = TextEditingController(text: edit?.className ?? '');
    _price = TextEditingController(text: edit != null ? fmt(edit.price) : '');
    _userEditedPrice = edit != null;

    final now = DateTime.now();
    _date =
        edit?.date ??
        (widget.currentMonth.year == now.year &&
                widget.currentMonth.month == now.month
            ? now
            : DateTime(widget.currentMonth.year, widget.currentMonth.month, 1));

    _price.addListener(_onPriceChanged);
    _cls.addListener(_onClassChanged);
  }

  double? _suggestedPriceFor(String clsName) {
    final matching =
        widget.existingLessons
            .where(
              (l) =>
                  l.institution == widget.institution &&
                  l.className.toLowerCase() == clsName.toLowerCase(),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return matching.isNotEmpty ? matching.last.price : null;
  }

  void _onPriceChanged() {
    if (_cls.text.trim().isNotEmpty && _price.text.trim().isNotEmpty) {
      final suggested = _suggestedPriceFor(_cls.text.trim());
      if (suggested != null && _price.text.trim() != fmt(suggested)) {
        _userEditedPrice = true;
      }
    }
  }

  void _onClassChanged() {
    if (_userEditedPrice) return;
    final suggested = _suggestedPriceFor(_cls.text.trim());
    if (suggested != null) {
      final formatted = fmt(suggested);
      if (_price.text != formatted) {
        _price.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    _cls.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final p = double.tryParse(_price.text.trim());
    if (_cls.text.trim().isEmpty || p == null || p < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل اسم القسم وثمناً صحيحاً للحصة')),
      );
      return;
    }

    final result = Lesson(
      id: widget.edit?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      date: _date,
      start: _start.text.trim(),
      end: _end.text.trim(),
      className: _cls.text.trim(),
      price: p,
      institution: widget.institution,
    );

    Navigator.pop(context, result);
  }

  Widget _field(TextEditingController c, String label, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: c,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.edit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'تعديل الحصة' : 'إضافة حصة — ${widget.institution}',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.event, color: ink),
              title: Text(
                '${_date.day} ${months[_date.month - 1]} ${_date.year}',
              ),
              subtitle: const Text('اضغط لتغيير التاريخ'),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
          ),
          Row(
            children: [
              Expanded(child: _field(_start, 'من (مثلاً 8 أو 08:30)')),
              const SizedBox(width: 12),
              Expanded(child: _field(_end, 'إلى (مثلاً 10 أو 10:00)')),
            ],
          ),
          _field(_cls, 'القسم (مثلاً 2AS)'),
          _field(_price, 'ثمن الحصة', number: true),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('حفظ الحصة', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
