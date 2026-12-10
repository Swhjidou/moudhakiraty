import 'package:flutter/material.dart';
import 'package:moudhakiraty/screens/institution_states_screen.dart';

import '../models/lesson.dart';
import '../services/storage_service.dart';
import '../utils/app_utils.dart';
import '../widgets/app_drawer.dart';
import '../screens/institution_states_screen.dart';
import 'lesson_form_screen.dart';
import 'net_summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<Lesson> lessons = [];
  List<String> institutions = [];
  String? selected;
  DateTime current = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _storage.loadData();
    setState(() {
      lessons = data.lessons;
      institutions = data.institutions;
      if (selected == null || !institutions.contains(selected)) {
        selected = institutions.isNotEmpty ? institutions.first : null;
      }
    });
  }

  Future<void> _save() => _storage.saveData(institutions, lessons);

  List<Lesson> lessonsOf(String inst) {
    final list = lessons
        .where(
          (l) =>
              l.institution == inst &&
              l.date.year == current.year &&
              l.date.month == current.month,
        )
        .toList();
    list.sort((a, b) {
      final cmpDate = a.date.compareTo(b.date);
      if (cmpDate != 0) return cmpDate;
      return a.start.compareTo(b.start);
    });
    return list;
  }

  double totalFor(String inst) =>
      lessonsOf(inst).fold(0.0, (s, l) => s + l.price);

  int totalMinutesFor(String inst) =>
      lessonsOf(inst).fold(0, (s, l) => s + (l.durationMinutes ?? 0));

  double get net => institutions.fold(0.0, (s, i) => s + totalFor(i));

  String get monthLabel => formatMonthLabel(current);

  void _shiftMonth(int d) =>
      setState(() => current = DateTime(current.year, current.month + d));

  Future<void> _addInstitution() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مؤسسة جديدة'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'اسم المؤسسة'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    c.dispose();

    if (name == null || name.isEmpty || institutions.contains(name)) return;
    setState(() {
      institutions.add(name);
      selected = name;
    });
    await _save();
  }

  Future<void> _deleteInstitution(String inst) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('حذف $inst؟'),
        content: const Text('ستُحذف المؤسسة وكل حصصها في جميع الأشهر.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      institutions.remove(inst);
      lessons.removeWhere((l) => l.institution == inst);
      if (selected == inst) {
        selected = institutions.isNotEmpty ? institutions.first : null;
      }
    });
    await _save();
  }

  Future<void> _openForm([Lesson? edit]) async {
    final inst = selected;
    if (inst == null) return;

    final result = await Navigator.push<Lesson>(
      context,
      MaterialPageRoute(
        builder: (_) => LessonFormScreen(
          institution: inst,
          currentMonth: current,
          existingLessons: lessons,
          edit: edit,
        ),
      ),
    );

    if (result == null) return;
    setState(() {
      final idx = lessons.indexWhere((l) => l.id == result.id);
      if (idx >= 0) {
        lessons[idx] = result;
      } else {
        lessons.add(result);
      }
    });
    await _save();
  }

  void _openStats(String inst) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InstitutionStatsScreen(
          institution: inst,
          monthLabel: monthLabel,
          lessons: lessonsOf(inst),
        ),
      ),
    );
  }

  void _openNet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NetSummaryScreen(
          monthLabel: monthLabel,
          institutions: institutions,
          countFor: (i) => lessonsOf(i).length,
          totalFor: totalFor,
          minutesFor: totalMinutesFor,
          net: net,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inst = selected;
    final items = inst == null ? <Lesson>[] : lessonsOf(inst);

    return Scaffold(
      drawer: AppDrawer(
        institutions: institutions,
        selected: selected,
        monthLabel: monthLabel,
        totalFor: totalFor,
        net: net,
        onSelect: (n) => setState(() => selected = n),
        onAddInstitution: _addInstitution,
        onDeleteInstitution: _deleteInstitution,
        onOpenNet: _openNet,
      ),
      appBar: AppBar(
        title: Text(inst ?? 'مذكرتي المالية'),
        actions: [
          if (inst != null)
            IconButton(
              tooltip: 'إحصائيات المؤسسة',
              onPressed: () => _openStats(inst),
              icon: const Icon(Icons.analytics_outlined),
            ),
          if (inst != null)
            IconButton(
              tooltip: 'حذف المؤسسة',
              onPressed: () => _deleteInstitution(inst),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: inst == null
          ? Center(
              child: FilledButton.icon(
                onPressed: _addInstitution,
                icon: const Icon(Icons.add_business_outlined),
                label: const Text('أضف أول مؤسسة'),
              ),
            )
          : Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                    Text(
                      monthLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                  ],
                ),
                Expanded(
                  child: items.isEmpty
                      ? const Center(
                          child: Text('لا حصص هذا الشهر — اضغط + لإضافة حصة'),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final l = items[i];
                            return Dismissible(
                              key: ValueKey(l.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.all(16),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) async {
                                final removed = l;
                                final index = lessons.indexOf(l);
                                setState(() => lessons.remove(l));
                                await _save();
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'تم حذف حصة ${removed.className}',
                                    ),
                                    action: SnackBarAction(
                                      label: 'تراجع',
                                      onPressed: () async {
                                        setState(() {
                                          lessons.insert(
                                            index.clamp(0, lessons.length),
                                            removed,
                                          );
                                        });
                                        await _save();
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: ListTile(
                                onTap: () => _openForm(l),
                                leading: CircleAvatar(
                                  child: Text('${l.date.day}'),
                                ),
                                title: Text(l.className),
                                subtitle: Text('${l.start} – ${l.end}'),
                                trailing: Text(
                                  fmt(l.price),
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: ink,
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Text(
                          'مجموع $inst (${items.length} حصة)',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          fmt(totalFor(inst)),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: inst == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: FloatingActionButton(
                onPressed: () => _openForm(),
                child: const Icon(Icons.add),
              ),
            ),
    );
  }
}
