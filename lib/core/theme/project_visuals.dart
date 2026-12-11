import 'package:material_ui/material_ui.dart';

abstract final class ProjectVisuals {
  static const List<String> colorHexPalette = [
    '#1F4E43',
    '#B36B27',
    '#1D4ED8',
    '#0E7C66',
    '#944C36',
    '#6D4C9D',
    '#0284C7',
    '#4F6B54',
  ];

  static const List<String> iconKeys = [
    'menu_book',
    'science',
    'code',
    'mosque',
    'edit_note',
    'calculate',
    'language',
    'folder',
  ];

  static Color parseColor(String hex, {Color fallback = const Color(0xFF1F4E43)}) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static IconData iconForKey(String key) => switch (key) {
        'menu_book' => Icons.menu_book_rounded,
        'science' => Icons.science_outlined,
        'code' => Icons.code_rounded,
        'mosque' => Icons.mosque_outlined,
        'edit_note' => Icons.edit_note_rounded,
        'calculate' => Icons.calculate_outlined,
        'language' => Icons.translate_rounded,
        _ => Icons.folder_outlined,
      };
}
