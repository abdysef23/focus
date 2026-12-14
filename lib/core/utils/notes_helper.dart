import 'package:material_ui/material_ui.dart';

/// Utilities for numbered daily notes, timestamps, and hashtag normalization.
abstract final class NotesHelper {
  static const int maxNotesLength = 20000;

  /// Clamps [text] to at most [maxLen] code units without splitting UTF-16
  /// surrogate pairs (e.g. trailing emojis).
  static String safeClamp(String text, [int maxLen = maxNotesLength]) {
    if (text.length <= maxLen) return text;
    var end = maxLen;
    if (end > 0) {
      final lastUnit = text.codeUnitAt(end - 1);
      if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
        end -= 1;
      }
    }
    return text.substring(0, end);
  }

  static final RegExp _tagRegex = RegExp(
    r'#([\p{L}\p{M}\p{N}_]+)',
    unicode: true,
  );

  static final RegExp _diacriticsRegex = RegExp(r'[\u064B-\u065F\u0670]');

  static final RegExp _numberedLineRegex = RegExp(r'^(\d+)\.\s*(.*)$');

  /// Extracts and normalizes `#tags` from [notesText].
  ///
  /// Normalization rules:
  /// - `أ / إ / آ` -> `ا`
  /// - `ة` -> `ه`
  /// - `ى` -> `ي`
  /// - Removes Arabic diacritics (tashkeel)
  /// - Preserves `"ال"` prefix (never stripped automatically).
  static List<String> extractAndNormalizeTags(String notesText) {
    final seen = <String>{};
    final result = <String>[];

    for (final match in _tagRegex.allMatches(notesText)) {
      final rawTag = match.group(1);
      if (rawTag == null || rawTag.isEmpty) continue;
      final normalized = normalizeTag(rawTag);
      if (normalized.isNotEmpty && seen.add(normalized)) {
        result.add(normalized);
      }
    }
    return result;
  }

  static String normalizeTag(String tag) {
    return tag
        .replaceAll(_diacriticsRegex, '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .trim()
        .toLowerCase();
  }

  /// Formats a `[HH:MM AM/PM]` timestamp snippet for insertion into notes.
  static String formatTimeTag(DateTime localTime) {
    final local = localTime.isUtc ? localTime.toLocal() : localTime;
    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '[$h:$m $period]';
  }

  /// Computes the next sequential line number for [notesText].
  static int nextLineNumber(String notesText) {
    if (notesText.trim().isEmpty) return 1;
    var maxNum = 0;
    final lines = notesText.split('\n');
    for (final line in lines) {
      final match = _numberedLineRegex.firstMatch(line.trimLeft());
      if (match != null) {
        final num = int.tryParse(match.group(1) ?? '');
        if (num != null && num > maxNum) {
          maxNum = num;
        }
      }
    }
    return maxNum > 0 ? maxNum + 1 : lines.length + 1;
  }

  /// Appends a numbered note line at the end of [currentNotes], clamping to
  /// [maxNotesLength].
  static String appendNumberedLine(String currentNotes, String lineContent) {
    final trimmed = lineContent.trim();
    if (trimmed.isEmpty) return currentNotes;
    final nextNum = nextLineNumber(currentNotes);
    final formattedLine = '$nextNum. $trimmed';
    final combined = currentNotes.trim().isEmpty
        ? formattedLine
        : '${currentNotes.trimRight()}\n$formattedLine';
    return safeClamp(combined);
  }

  /// Applies automatic numbering when the user presses Enter in a single-line
  /// transition, or removes an empty `N. ` prefix when pressing Enter twice.
  static TextEditingValue handleNumberedNewline({
    required TextEditingValue previous,
    required TextEditingValue next,
  }) {
    // Auto-prefix "1. " when typing the first character into an empty field.
    if (previous.text.isEmpty &&
        next.text.length == 1 &&
        next.text != '\n' &&
        !RegExp(r'\d').hasMatch(next.text)) {
      final prefixed = '1. ${next.text}';
      return TextEditingValue(
        text: prefixed,
        selection: TextSelection.collapsed(offset: prefixed.length),
      );
    }

    if (next.text.length <= previous.text.length) return next;
    final insertedCount = next.text.length - previous.text.length;
    if (insertedCount != 1) return next;

    final cursor = next.selection.baseOffset;
    if (cursor <= 0 || cursor > next.text.length) return next;
    if (next.text[cursor - 1] != '\n') return next;

    final beforeNewline = next.text.substring(0, cursor - 1);
    final lastLineStart = beforeNewline.lastIndexOf('\n') + 1;
    final previousLine = beforeNewline.substring(lastLineStart);

    final match = _numberedLineRegex.firstMatch(previousLine);
    if (match == null) return next;

    final currentNum = int.tryParse(match.group(1) ?? '');
    if (currentNum == null) return next;
    final body = (match.group(2) ?? '').trim();

    // Pressing Enter on an empty numbered line (e.g. "3. ") clears it.
    if (body.isEmpty) {
      final cleanedBefore = beforeNewline.substring(0, lastLineStart);
      final afterNewline = next.text.substring(cursor);
      final updatedText = '$cleanedBefore$afterNewline';
      return TextEditingValue(
        text: updatedText,
        selection: TextSelection.collapsed(offset: cleanedBefore.length),
      );
    }

    final prefix = '${currentNum + 1}. ';
    final updatedText =
        '${next.text.substring(0, cursor)}$prefix${next.text.substring(cursor)}';
    if (updatedText.length > maxNotesLength) return next;

    return TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: cursor + prefix.length),
    );
  }
}
