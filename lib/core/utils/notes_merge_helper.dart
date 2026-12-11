import 'notes_helper.dart';

/// Line-level merge for `daily_logs.notes_text` across offline devices.
///
/// Rules (Section 11):
/// * Identical lines are never duplicated.
/// * Unique lines from both devices are preserved.
/// * Real conflicts on the same numbered slot include both versions separated
///   by `--- [تعديل من جهاز آخر] ---`.
/// * Line numbers are re-indexed sequentially after merging.
abstract final class NotesMergeHelper {
  static const String conflictSeparator = '--- [تعديل من جهاز آخر] ---';

  static final RegExp _leadingNumberRegex = RegExp(r'^\d+\.\s*');

  static String merge({
    required String localText,
    required String remoteText,
  }) {
    final localNorm = localText.trim();
    final remoteNorm = remoteText.trim();

    if (localNorm.isEmpty) return remoteText;
    if (remoteNorm.isEmpty) return localText;
    if (localNorm == remoteNorm) return localText;

    final localLines = _splitCleanLines(localText);
    final remoteLines = _splitCleanLines(remoteText);

    final localBodies = localLines.map(_stripLeadingNumber).toList();
    final remoteBodies = remoteLines.map(_stripLeadingNumber).toList();

    final seenBodies = <String>{};
    final mergedBodies = <String>[];

    final minLen = localBodies.length < remoteBodies.length
        ? localBodies.length
        : remoteBodies.length;

    // Walk aligned slots first: identical -> keep once; different -> keep both
    // if neither already exists elsewhere, marking true same-slot edits.
    final remoteSet = remoteBodies.toSet();
    final localSet = localBodies.toSet();

    for (var i = 0; i < minLen; i++) {
      final l = localBodies[i];
      final r = remoteBodies[i];

      if (l == r) {
        if (seenBodies.add(l)) mergedBodies.add(l);
      } else if (!localSet.contains(r) && !remoteSet.contains(l)) {
        // Both devices modified this same line slot independently.
        if (seenBodies.add(l)) mergedBodies.add(l);
        mergedBodies.add(conflictSeparator);
        if (seenBodies.add(r)) mergedBodies.add(r);
      } else {
        if (seenBodies.add(l)) mergedBodies.add(l);
        if (seenBodies.add(r)) mergedBodies.add(r);
      }
    }

    for (var i = minLen; i < localBodies.length; i++) {
      final l = localBodies[i];
      if (seenBodies.add(l)) mergedBodies.add(l);
    }
    for (var i = minLen; i < remoteBodies.length; i++) {
      final r = remoteBodies[i];
      if (seenBodies.add(r)) mergedBodies.add(r);
    }

    final renumbered = <String>[];
    var number = 1;
    for (final line in mergedBodies) {
      if (line == conflictSeparator) {
        renumbered.add(conflictSeparator);
      } else {
        renumbered.add('$number. $line');
        number++;
      }
    }

    final joined = renumbered.join('\n');
    if (joined.length <= NotesHelper.maxNotesLength) return joined;
    return joined.substring(0, NotesHelper.maxNotesLength);
  }

  static List<String> _splitCleanLines(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  static String _stripLeadingNumber(String line) {
    if (line == conflictSeparator) return line;
    return line.replaceFirst(_leadingNumberRegex, '').trim();
  }
}
