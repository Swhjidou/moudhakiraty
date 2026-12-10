import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/lesson.dart';

class StorageService {
  static const _lessonsKey = 'lessons';
  static const _institutionsKey = 'institutions';
  static const _legacyInstKey = 'institution';

  Future<({List<Lesson> lessons, List<String> institutions})> loadData() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_lessonsKey);
    final legacy = p.getString(_legacyInstKey) ?? 'مؤسستي';

    final loadedLessons = <Lesson>[];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List;
      for (final e in decoded) {
        loadedLessons.add(Lesson.fromJson(e as Map<String, dynamic>, legacy));
      }
    }

    final loadedInsts = List<String>.from(
      p.getStringList(_institutionsKey) ?? [],
    );
    for (final l in loadedLessons) {
      if (l.institution.isNotEmpty && !loadedInsts.contains(l.institution)) {
        loadedInsts.add(l.institution);
      }
    }

    return (lessons: loadedLessons, institutions: loadedInsts);
  }

  Future<void> saveData(List<String> institutions, List<Lesson> lessons) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_institutionsKey, institutions);
    await p.setString(
      _lessonsKey,
      jsonEncode(lessons.map((l) => l.toJson()).toList()),
    );
  }
}
