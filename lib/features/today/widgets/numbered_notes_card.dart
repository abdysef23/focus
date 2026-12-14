import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/notes_helper.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';

class NumberedNotesCard extends ConsumerStatefulWidget {
  const NumberedNotesCard({
    super.key,
    required this.logicalDate,
    required this.notesText,
    required this.extractedTags,
    required this.onSaveNotes,
    required this.onOpenQuickCapture,
  });

  final String logicalDate;
  final String notesText;
  final List<String> extractedTags;
  final Future<void> Function(String text) onSaveNotes;
  final VoidCallback onOpenQuickCapture;

  @override
  ConsumerState<NumberedNotesCard> createState() => _NumberedNotesCardState();
}

class _NumberedNotesCardState extends ConsumerState<NumberedNotesCard> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AppLifecycleListener _lifecycleListener;
  late TodayRepository _cachedTodayRepo;
  late final SyncController _cachedSyncCtrl;

  Timer? _debounceTimer;
  String _lastSavedText = '';
  bool _isDirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _cachedTodayRepo = ref.read(todayRepositoryProvider);
    _cachedSyncCtrl = ref.read(syncControllerProvider.notifier);
    _lastSavedText = widget.notesText;
    _controller = TextEditingController(text: widget.notesText);
    _focusNode = FocusNode()..addListener(_handleFocusChange);
    _lifecycleListener = AppLifecycleListener(
      onPause: _flushImmediately,
      onInactive: _flushImmediately,
      onDetach: _flushImmediately,
      onHide: _flushImmediately,
    );
  }

  @override
  void didUpdateWidget(covariant NumberedNotesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.logicalDate != widget.logicalDate) {
      _debounceTimer?.cancel();
      if (_isDirty || _controller.text != _lastSavedText) {
        final pendingText = _controller.text;
        unawaited(
          _cachedTodayRepo
              .updateNotes(
                date: oldWidget.logicalDate,
                notesText: pendingText,
              )
              .then((_) => _cachedSyncCtrl.scheduleInactivitySync()),
        );
      }
      _isDirty = false;
      _lastSavedText = widget.notesText;
      _controller.text = widget.notesText;
    } else if (!_isDirty &&
        widget.notesText != _lastSavedText &&
        widget.notesText != _controller.text) {
      _lastSavedText = widget.notesText;
      _controller.value = TextEditingValue(
        text: widget.notesText,
        selection: TextSelection.collapsed(offset: widget.notesText.length),
      );
    }
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      _flushImmediately();
    }
  }

  void _onChanged(String value) {
    final nextDirty = value != _lastSavedText;
    if (nextDirty != _isDirty && mounted) {
      setState(() => _isDirty = nextDirty);
    } else {
      _isDirty = nextDirty;
    }
    _debounceTimer?.cancel();
    if (!_isDirty) return;
    _debounceTimer = Timer(const Duration(milliseconds: 500), _flushImmediately);
  }

  Future<void> _flushImmediately() async {
    _debounceTimer?.cancel();
    final current = _controller.text;
    if (!_isDirty && current == _lastSavedText) return;

    if (mounted) {
      setState(() {
        _isSaving = true;
      });
    }
    _lastSavedText = current;
    _isDirty = false;
    await _persistNotesSafe(current);
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _persistNotesSafe(String text) async {
    if (mounted) {
      await widget.onSaveNotes(text);
    } else {
      await _cachedTodayRepo.updateNotes(
        date: widget.logicalDate,
        notesText: text,
      );
      _cachedSyncCtrl.scheduleInactivitySync();
    }
  }

  void _insertTimestamp() {
    final tag = '${NotesHelper.formatTimeTag(DateTime.now())} ';
    final value = _controller.value;
    final text = value.text;
    final selection = value.selection;

    String updated;
    int nextOffset;

    if (selection.isValid && selection.start >= 0) {
      updated = text.replaceRange(selection.start, selection.end, tag);
      nextOffset = selection.start + tag.length;
    } else if (text.trim().isEmpty) {
      updated = '1. $tag';
      nextOffset = updated.length;
    } else {
      final separator = text.endsWith('\n') || text.endsWith(' ') ? '' : ' ';
      updated = '$text$separator$tag';
      nextOffset = updated.length;
    }

    if (updated.length > NotesHelper.maxNotesLength) return;

    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: nextOffset),
    );
    _onChanged(updated);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    if (_isDirty || _controller.text != _lastSavedText) {
      unawaited(
        _cachedTodayRepo
            .updateNotes(date: widget.logicalDate, notesText: _controller.text)
            .then((_) => _cachedSyncCtrl.scheduleInactivitySync()),
      );
    }
    _lifecycleListener.dispose();
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TodayRepository>(todayRepositoryProvider, (_, next) {
      _cachedTodayRepo = next;
    });
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.todayNotesTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  _isSaving || _isDirty
                      ? l10n.todayNotesSavingLabel
                      : l10n.todayAutoSavedLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _isSaving || _isDirty
                        ? theme.colorScheme.secondary
                        : tokens.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 8,
              minLines: 4,
              maxLength: NotesHelper.maxNotesLength,
              onChanged: _onChanged,
              inputFormatters: [
                _NumberedNewlineFormatter(),
              ],
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
              decoration: InputDecoration(
                hintText: l10n.todayNotesHint,
                filled: true,
                fillColor: tokens.subtleSurface,
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
              ),
            ),
            if (widget.extractedTags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.todayNotesTagsTitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final tag in widget.extractedTags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.warningAmberColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                      child: Text(
                        '#$tag',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tokens.warningAmberColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onOpenQuickCapture,
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text(l10n.todayQuickCaptureButton),
                ),
                OutlinedButton.icon(
                  onPressed: _insertTimestamp,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(l10n.todayInsertTimeButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberedNewlineFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return NotesHelper.handleNumberedNewline(
      previous: oldValue,
      next: newValue,
    );
  }
}
