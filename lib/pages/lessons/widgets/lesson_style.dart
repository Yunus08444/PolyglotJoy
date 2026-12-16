import 'package:flutter/material.dart';

/// Each lesson topic has its own gradient and icon, matched by title.
const _styles = <String, (List<Color>, IconData)>{
  'Основы': (
    [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    Icons.auto_stories_rounded,
  ),
  'Грамматика': ([Color(0xFFEC4899), Color(0xFFF43F5E)], Icons.abc_rounded),
  'Словарь': ([Color(0xFF06B6D4), Color(0xFF3B82F6)], Icons.menu_book_rounded),
  'Разговорная': (
    [Color(0xFF10B981), Color(0xFF34D399)],
    Icons.record_voice_over_rounded,
  ),
  'Аудирование': (
    [Color(0xFFF59E0B), Color(0xFFEF4444)],
    Icons.headphones_rounded,
  ),
  'Письмо': ([Color(0xFF8B5CF6), Color(0xFFD946EF)], Icons.edit_note_rounded),
  'Чтение': (
    [Color(0xFF14B8A6), Color(0xFF2DD4BF)],
    Icons.library_books_rounded,
  ),
  'Культура': ([Color(0xFFF97316), Color(0xFFFBBF24)], Icons.public_rounded),
};

(List<Color>, IconData) _styleFor(String title) {
  for (final entry in _styles.entries) {
    if (title.contains(entry.key)) return entry.value;
  }
  return (const [Color(0xFF6366F1), Color(0xFF8B5CF6)], Icons.school_rounded);
}

List<Color> lessonGradient(String title) => _styleFor(title).$1;

IconData lessonIcon(String title) => _styleFor(title).$2;
