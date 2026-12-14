import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/repositories/today_repository.dart';
import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/notes_merge_helper.dart';
import '../../core/utils/utc_time.dart';

SupabaseClient? _tryGetSupabaseClient() {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
}

class AuthStateSnapshot {
  const AuthStateSnapshot({
    required this.userId,
    required this.email,
    required this.isAuthenticated,
  });

  final String userId;
  final String? email;
  final bool isAuthenticated;

  static const guest = AuthStateSnapshot(
    userId: kDefaultLocalUserId,
    email: null,
    isAuthenticated: false,
  );
}

class AuthController extends Notifier<AuthStateSnapshot> {
  Future<void>? _pendingMigration;

  Future<void> _activateAuthenticatedUser(User user) async {
    try {
      await (_pendingMigration ??= _migrateGuestDataToUser(user.id));
    } finally {
      _pendingMigration = null;
    }
    if (!ref.mounted) return;
    state = AuthStateSnapshot(
      userId: user.id,
      email: user.email,
      isAuthenticated: true,
    );
  }

  @override
  AuthStateSnapshot build() {
    final client = _tryGetSupabaseClient();
    if (client == null) return AuthStateSnapshot.guest;

    final sub = client.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user == null) {
        state = AuthStateSnapshot.guest;
      } else {
        unawaited(_activateAuthenticatedUser(user));
      }
    });
    ref.onDispose(sub.cancel);

    final currentUser = client.auth.currentUser;
    if (currentUser == null) return AuthStateSnapshot.guest;
    return AuthStateSnapshot(
      userId: currentUser.id,
      email: currentUser.email,
      isAuthenticated: true,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _tryGetSupabaseClient();
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    final res = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user != null) {
      await _activateAuthenticatedUser(user);
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _tryGetSupabaseClient();
    if (client == null) {
      throw StateError('Supabase is not initialized.');
    }
    final res = await client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user != null && res.session != null) {
      await _activateAuthenticatedUser(user);
      return true;
    }
    return false; // Email confirmation required if enabled in Supabase
  }

  Future<void> signOut() async {
    final client = _tryGetSupabaseClient();
    if (client != null) {
      await client.auth.signOut();
    }
    state = AuthStateSnapshot.guest;
  }

  /// Reassigns and merges any offline guest rows created under
  /// [kDefaultLocalUserId] into [newUserId] safely without UNIQUE collisions.
  Future<void> _migrateGuestDataToUser(String newUserId) async {
    final db = ref.read(appDatabaseProvider);
    await migrateGuestDataToUser(db, newUserId);
  }

  /// Exposed helper for safe guest-to-user migration on login and re-login.
  static Future<void> migrateGuestDataToUser(
    AppDatabase db,
    String newUserId,
  ) async {
    if (newUserId == kDefaultLocalUserId) return;
    final now = UtcTime.now();

    await db.transaction(() async {
      // Settings: id must equal userId on Supabase.
      final guestSettings = await (db.select(db.settings)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .getSingleOrNull();
      final existingUserSettings = await (db.select(db.settings)
            ..where((t) => t.id.equals(newUserId)))
          .getSingleOrNull();
      if (guestSettings != null && existingUserSettings == null) {
        await db.into(db.settings).insert(
              SettingsCompanion.insert(
                id: newUserId,
                userId: newUserId,
                weekStartDay: Value(guestSettings.weekStartDay),
                dayCutoffHour: Value(guestSettings.dayCutoffHour),
                reminderTime: Value(guestSettings.reminderTime),
                morningReminderTime: Value(guestSettings.morningReminderTime),
                streakThresholdDefault:
                    Value(guestSettings.streakThresholdDefault),
                pomodoroFocusMin: Value(guestSettings.pomodoroFocusMin),
                pomodoroBreakMin: Value(guestSettings.pomodoroBreakMin),
                monthlyTargetPercent: Value(guestSettings.monthlyTargetPercent),
                shortBreakMin: Value(guestSettings.shortBreakMin),
                longBreakMin: Value(guestSettings.longBreakMin),
                longBreakInterval: Value(guestSettings.longBreakInterval),
                autoStartPomodoro: Value(guestSettings.autoStartPomodoro),
                autoStartBreak: Value(guestSettings.autoStartBreak),
                disableBreaks: Value(guestSettings.disableBreaks),
                endingSoonAlertMin: Value(guestSettings.endingSoonAlertMin),
                dailyFocusBudgetMin: Value(guestSettings.dailyFocusBudgetMin),
                effectiveDayHours: Value(guestSettings.effectiveDayHours),
                defaultTaskEstimateMin:
                    Value(guestSettings.defaultTaskEstimateMin),
                weeklyReviewDay: Value(guestSettings.weeklyReviewDay),
                createdAt: guestSettings.createdAt,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (db.delete(db.settings)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .go();

      // 1) Detect & merge colliding (newUserId, date) rows in daily_logs BEFORE
      // updating user_id to avoid UNIQUE(user_id, date) constraint crashes.
      final guestLogs = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .get();
      for (final gLog in guestLogs) {
        final existingUserLog = await (db.select(db.dailyLogs)
              ..where((t) =>
                  t.userId.equals(newUserId) & t.date.equals(gLog.date)))
            .getSingleOrNull();
        if (existingUserLog != null) {
          final mergedNotes = NotesMergeHelper.merge(
            localText: gLog.notesText,
            remoteText: existingUserLog.notesText,
          );
          final mergedTags = NotesHelper.extractAndNormalizeTags(mergedNotes);
          await (db.update(db.dailyLogs)
                ..where((t) => t.id.equals(existingUserLog.id)))
              .write(
            DailyLogsCompanion(
              notesText: Value(mergedNotes),
              extractedTags: Value(mergedTags),
              productivityScore: Value(
                existingUserLog.productivityScore ?? gLog.productivityScore,
              ),
              antiWasteScore: Value(
                existingUserLog.antiWasteScore ?? gLog.antiWasteScore,
              ),
              highlight: Value(
                (existingUserLog.highlight?.isNotEmpty ?? false)
                    ? existingUserLog.highlight
                    : gLog.highlight,
              ),
              dayType: Value(
                existingUserLog.dayType != 'normal'
                    ? existingUserLog.dayType
                    : gLog.dayType,
              ),
              sleepHours: Value(existingUserLog.sleepHours ?? gLog.sleepHours),
              energyLevel:
                  Value(existingUserLog.energyLevel ?? gLog.energyLevel),
              closedAt: Value(existingUserLog.closedAt ?? gLog.closedAt),
              deletedAt: existingUserLog.deletedAt != null &&
                      gLog.deletedAt == null
                  ? const Value(null)
                  : Value(existingUserLog.deletedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          await (db.delete(db.dailyLogs)..where((t) => t.id.equals(gLog.id)))
              .go();
        }
      }

      // 2) Delete colliding guest daily_stats rows (recomputed lazily/on sync).
      await db.customStatement(
        'DELETE FROM daily_stats WHERE user_id = ? AND date IN (SELECT date FROM daily_stats WHERE user_id = ?)',
        [kDefaultLocalUserId, newUserId],
      );

      // 3) Resolve colliding (newUserId, week_start_date) rows in weekly_reviews.
      final guestReviews = await (db.select(db.weeklyReviews)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .get();
      for (final gRev in guestReviews) {
        final existingRev = await (db.select(db.weeklyReviews)
              ..where((t) =>
                  t.userId.equals(newUserId) &
                  t.weekStartDate.equals(gRev.weekStartDate)))
            .getSingleOrNull();
        if (existingRev != null) {
          final mergedAdj = NotesMergeHelper.merge(
            localText: gRev.nextWeekAdjustment,
            remoteText: existingRev.nextWeekAdjustment,
          );
          await (db.update(db.weeklyReviews)
                ..where((t) => t.id.equals(existingRev.id)))
              .write(
            WeeklyReviewsCompanion(
              nextWeekAdjustment: Value(mergedAdj),
              deletedAt: existingRev.deletedAt != null && gRev.deletedAt == null
                  ? const Value(null)
                  : Value(existingRev.deletedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          await (db.delete(db.weeklyReviews)
                ..where((t) => t.id.equals(gRev.id)))
              .go();
        }
      }

      // Reassign user_id on user-owned tables and mark unsynced.
      for (final tableSql in [
        'projects',
        'inbox_items',
        'daily_logs',
        'recurring_tasks',
        'tasks',
        'challenges',
        'challenge_logs',
        'weekly_reviews',
        'pomodoro_sessions',
        'time_waste_entries',
        'calendar_events',
      ]) {
        await db.customStatement(
          'UPDATE $tableSql SET user_id = ?, is_synced = 0 WHERE user_id = ?',
          [newUserId, kDefaultLocalUserId],
        );
      }
      await db.customStatement(
        'UPDATE daily_stats SET user_id = ? WHERE user_id = ?',
        [newUserId, kDefaultLocalUserId],
      );
      await db.customStatement(
        'UPDATE active_timers SET user_id = ? WHERE user_id = ?',
        [newUserId, kDefaultLocalUserId],
      );
      // Ensure deterministic IDs for daily_logs match the new userId where safe.
      final logs = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(newUserId)))
          .get();
      for (final log in logs) {
        final expectedId = DeterministicUuid.forDailyLog(
          userId: newUserId,
          date: log.date,
        );
        if (log.id != expectedId) {
          final conflict = await (db.select(db.dailyLogs)
                ..where((t) => t.id.equals(expectedId)))
              .getSingleOrNull();
          if (conflict == null) {
            await db.customStatement(
              'UPDATE daily_logs SET id = ? WHERE id = ?',
              [expectedId, log.id],
            );
          }
        }
      }

      // Ensure deterministic IDs for weekly_reviews match the new userId where safe.
      final reviews = await (db.select(db.weeklyReviews)
            ..where((t) => t.userId.equals(newUserId)))
          .get();
      for (final review in reviews) {
        final expectedId = DeterministicUuid.forWeeklyReview(
          userId: newUserId,
          weekStartDate: review.weekStartDate,
        );
        if (review.id != expectedId) {
          final conflict = await (db.select(db.weeklyReviews)
                ..where((t) => t.id.equals(expectedId)))
              .getSingleOrNull();
          if (conflict == null) {
            await db.customStatement(
              'UPDATE weekly_reviews SET id = ? WHERE id = ?',
              [expectedId, review.id],
            );
          }
        }
      }
    });
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthStateSnapshot>(AuthController.new);

final activeUserIdProvider = Provider<String>((ref) {
  return ref.watch(authControllerProvider).userId;
});
