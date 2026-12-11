import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

class ProjectWithStats {
  const ProjectWithStats({
    required this.project,
    required this.incompleteTasks,
    required this.completedTasks,
    required this.totalEstimatedMinutes,
    required this.totalFocusedMinutes,
  });

  final Project project;
  final int incompleteTasks;
  final int completedTasks;
  final int totalEstimatedMinutes;
  final int totalFocusedMinutes;
}

class ProjectsRepository {
  ProjectsRepository(this._db, {this.userId = kDefaultLocalUserId});

  final AppDatabase _db;
  final String userId;

  Stream<List<Project>> watchProjects({bool includeArchived = false}) {
    return (_db.select(_db.projects)
          ..where((t) {
            final base = t.userId.equals(userId) & t.deletedAt.isNull();
            return includeArchived ? base : (base & t.isArchived.equals(false));
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Stream<List<ProjectWithStats>> watchProjectsWithStats({
    bool includeArchived = false,
  }) {
    final archivedFilter = includeArchived ? '' : 'AND p.is_archived = 0';
    final query = _db.customSelect(
      '''
      SELECT
        p.id,
        p.user_id,
        p.name,
        p.color_hex,
        p.icon,
        p.sort_order,
        p.is_archived,
        p.created_at,
        p.updated_at,
        p.server_updated_at,
        p.deleted_at,
        p.is_synced,
        COALESCE((
          SELECT COUNT(*)
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 0
            AND NOT EXISTS (
              SELECT 1 FROM tasks sub
              WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
            )
        ), 0) AS incomplete_tasks,
        COALESCE((
          SELECT COUNT(*)
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 1
            AND NOT EXISTS (
              SELECT 1 FROM tasks sub
              WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
            )
        ), 0) AS completed_tasks,
        COALESCE((
          SELECT SUM(
            CASE
              WHEN NOT EXISTS (
                SELECT 1 FROM tasks sub
                WHERE sub.parent_task_id = t.id AND sub.deleted_at IS NULL
              ) THEN t.estimated_minutes
              WHEN COALESCE((
                SELECT SUM(sub.estimated_minutes)
                FROM tasks sub
                WHERE sub.parent_task_id = t.id
                  AND sub.deleted_at IS NULL
                  AND sub.is_completed = 0
              ), 0) = 0 THEN t.estimated_minutes
              ELSE 0
            END
          )
          FROM tasks t
          WHERE t.user_id = p.user_id
            AND t.project_id = p.id
            AND t.deleted_at IS NULL
            AND t.is_completed = 0
        ), 0) AS total_estimated_minutes,
        COALESCE((
          SELECT SUM(
            CASE
              WHEN ps.actual_duration_sec > 0 THEN ps.actual_duration_sec
              ELSE ps.duration_sec
            END
          ) / 60
          FROM pomodoro_sessions ps
          WHERE ps.user_id = p.user_id
            AND ps.project_id = p.id
            AND ps.kind = 'focus'
            AND ps.deleted_at IS NULL
        ), 0) AS total_focused_minutes
      FROM projects p
      WHERE p.user_id = ?
        AND p.deleted_at IS NULL
        $archivedFilter
      ORDER BY p.sort_order ASC, p.created_at ASC
      ''',
      variables: [Variable.withString(userId)],
      readsFrom: {_db.projects, _db.tasks, _db.pomodoroSessions},
    );

    return query.watch().map((rows) {
      return [
        for (final r in rows)
          ProjectWithStats(
            project: Project(
              id: r.read<String>('id'),
              userId: r.read<String>('user_id'),
              name: r.read<String>('name'),
              colorHex: r.read<String>('color_hex'),
              icon: r.read<String>('icon'),
              sortOrder: r.read<int>('sort_order'),
              isArchived: r.read<int>('is_archived') != 0,
              createdAt: DateTime.parse(r.read<String>('created_at')).toUtc(),
              updatedAt: DateTime.parse(r.read<String>('updated_at')).toUtc(),
              serverUpdatedAt: r.readNullable<String>('server_updated_at') != null
                  ? DateTime.parse(r.read<String>('server_updated_at')).toUtc()
                  : null,
              deletedAt: r.readNullable<String>('deleted_at') != null
                  ? DateTime.parse(r.read<String>('deleted_at')).toUtc()
                  : null,
              isSynced: r.read<int>('is_synced') != 0,
            ),
            incompleteTasks: r.read<int>('incomplete_tasks'),
            completedTasks: r.read<int>('completed_tasks'),
            totalEstimatedMinutes: r.read<int>('total_estimated_minutes'),
            totalFocusedMinutes: r.read<int>('total_focused_minutes'),
          ),
      ];
    });
  }

  Future<String> createProject({
    required String name,
    String colorHex = '#1F4E43',
    String icon = 'menu_book',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Project name cannot be empty.');
    }
    final existing = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.projects).insert(
          ProjectsCompanion.insert(
            id: id,
            userId: userId,
            name: trimmed,
            colorHex: Value(colorHex),
            icon: Value(icon),
            sortOrder: Value(existing.length),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateProject({
    required String id,
    String? name,
    String? colorHex,
    String? icon,
  }) async {
    final now = UtcTime.now();
    await (_db.update(_db.projects)..where((t) => t.id.equals(id))).write(
      ProjectsCompanion(
        name: name != null && name.trim().isNotEmpty
            ? Value(name.trim())
            : const Value.absent(),
        colorHex: colorHex != null ? Value(colorHex) : const Value.absent(),
        icon: icon != null ? Value(icon) : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> setProjectArchived(String id, bool archived) async {
    final now = UtcTime.now();
    await (_db.update(_db.projects)..where((t) => t.id.equals(id))).write(
      ProjectsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return ProjectsRepository(db, userId: userId);
});

final projectsWithStatsStreamProvider =
    StreamProvider.family<List<ProjectWithStats>, bool>((ref, includeArchived) {
  return ref
      .watch(projectsRepositoryProvider)
      .watchProjectsWithStats(includeArchived: includeArchived);
});
