# خطة المرحلة 5D (النسخة النهائية v3 — Verified & Hardened)

> **تعليمات إلزامية للـ AI Coding Agent:**
>
> 1. **السياق الفعلي للمشروع:**
>
>    * المراحل 1–4 و**5A** و**5B** وإصلاحات P0/P1 الأساسية مبنية فعلياً في الكود.
>
>    * إصدار قاعدة Drift المحلية الحالي هو **`schemaVersion = 4`** (`lib/data/local/database.dart`) ← يُرقّى في `5D-1A-i` إلى **`5`**.
>
>    * إصدار مزامنة Supabase الحالي هو **`supportedSchemaVersion = 3`** (`lib/data/sync/sync_service.dart` وجدول `app_metadata`) ← يُرقّى في `5D-1C` إلى **`4`** كآخر خطوة بعد اكتمال الجداول والـ RPC.
>
>    * المرحلة **5C مؤجَّلة تماماً** ولا يُبنى منها أي جزء.
>
> 2. **التنفيذ المرحلي الصارم:** تُقسَّم الخطة إلى 9 خطوات صغيرة ومعزولة: **`5D-0` ← `5D-1A-i` ← `5D-1A-ii` ← `5D-1C` ← `5D-1B` ← `5D-1D` ← `5D-2` ← `5D-3` ← `5D-4`**.
>
>    * **نفّذ `5D-0` فقط الآن**، واجتز `flutter analyze` والـ Unit Tests الخاصة بها، ثم **توقف تماماً** قبل الانتقال للخطوة التالية.
>
> 3. **قواعد الثبات (Strict Invariants):**
>
>    * لا تكسر حسابات المهام الورقية (Leaf-only math)، تجميد اليوم (`closed_at`)، الـ Carry-Over، أو **صفر طلبات شبكة أثناء `TimerStatus.running`**.
>
>    * لا تُنشئ أي موديول خاص بـ "الصلوات"؛ ما ظهر في لقطات الشاشة مجرد مهمة عادية أضافها المستخدم.
>
>    * حافظ على التوقيت بـ **UTC خالص** (`epochSeconds`) لمنع أي عطب مع التوقيت الصيفي/الشتوي (DST) أو سبات الجهاز.

## المرحلة `5D-0` — الأمان قبل الترقية وإصلاحات الاستقرار والأداء (يُنفَّذ أولاً)

1. **نسخة احتياطية وإثبات قابلية الاستعادة (Pre-Migration Safety):**

   * تنفيذ `pg_dump` يدوي لقاعدة Supabase قبل أي تغيير على السيرفر.

   * إنشاء `drift_dev` schema dump لإصدار `v4` وتجهيز اختبارات `SchemaVerifier` ضده.

   * نقل النسخ الاحتياطي المحلي قبل الهجرة إلى ما **قبل فتح/ترقية Drift** (بعد فحص `PRAGMA user_version`) بدلاً من تشغيله داخل `onUpgrade` على نفس الاتصال المفتوح، مع **إزالة `catch (_) {}` الصامت**: أي فشل في النسخ الاحتياطي يُوقف الترقية فوراً ويعرض للمستخدم شاشة خطأ واضحة مع زر **"إعادة المحاولة"**.

2. **إصلاحات حرجة في المزامنة والذاكرة والاستعلامات:**

   * **`_mergeRemoteDailyLog` (`sync_service.dart`):** إخضاع `deleted_at` لنفس شرط `localWinsScalars` حتى لا يُخفى سجل له تعديل محلي أحدث.

   * **سياسة الـ Tombstones (`sync_service.dart`):** إيقاف حذف الـ Tombstones من Supabase (`deleteOldTombstones` لا تُستدعى على السيرفر) لمنع إحياء الصفوف المحذوفة من الأجهزة التي تغيب >30 يوماً (حجمها ضئيل لمستخدم واحد على Free Tier).

   * **إيقاف Reactive Query Storms (`analytics_repository.dart` و`today_repository.dart`):**

     * تحديث `_analyticsDataVersionProvider` ليشمل `COUNT(*)` و`MAX(server_updated_at)` (حتى يلتقط الـ pull الأقدم زمنياً)، مع استبعاد تعديل `notes_text` وحده من إيقاظ التحليلات والـ Streak.

     * إضافة `.autoDispose` لـ `periodAnalyticsProvider` مع **فصل الـ Heatmap السنوية (182 يوماً)** في `yearlyHeatmapProvider(todayDate)` مستقل ومخبّأ حتى لا يُعاد تحميلها عند التنقل بين اليوم/الأسبوع/الشهر.

     * تضييق استعلام `watchCurrentStreak` وإضافة `.distinct()` لمنع إعادة الحساب مع كل حفظ للملاحظات.

   * **تأمين تهيئة المؤقت (`timer_controller.dart`):** إضافة `generation token` و`Future _ready` تنتظره `start()` و`pause()` لمنع سباق `_initializeOnStartup()` مع تفاعل المستخدم المبكر أو تبديل `activeUserIdProvider`.

   * **إصلاح بطء وتقطيع ظهور الكيبورد (Keyboard Jank Fix):**

     * في `app_shell.dart`: الاعتماد على `MediaQuery.sizeOf(context).width` لتحديد وضع الديسكتوب (`>= 840px`) بدلاً من `LayoutBuilder` يلتقط تغيّر الارتفاع فيعيد بناء الـ `IndexedStack` وكل التبويبات المثبتة مع كل Frame لظهور الكيبورد.

     * في كل الـ Bottom Sheets (`today_sheets.dart` و`focus_timer_screen.dart`): عزل `MediaQuery.viewInsetsOf(context).bottom` داخل Widget فرعي صغير في أسفل الشيت فقط (`_KeyboardSpacer`) بدل إعادة بناء كامل محتوى الشيت مع كل Frame.

     * تخزين `DateFormat` / النص المنسّق للتاريخ في `TodayHeaderCard` وعدم إنشائه مع كل `build()`، وتغليف البطاقات الثقيلة بـ `RepaintBoundary`، وعدم جدولة `addPostFrameCallback` في `TodayScreen.build()` إلا عندما `todayDate != _initializedDate`.

   * **تنظيف:** حذف الملفين الفارغين `lib/features/part1_logic.txt` و`lib/features/part2_ui.txt`.

## المرحلة `5D-1A-i` — ترقية الـ Schema وهجرة البيانات فقط (بلا تغيير واجهة)

1. **ترقية Drift (`v4 → v5`) وSupabase Expand SQL:**

   * تحديث `tasks`: جعل `date` يقبل `NULL` (باستخدام `m.alterTable(TableMigration(tasks, ...))` في SQLite، و`ALTER COLUMN date DROP NOT NULL` في Postgres)، وإضافة:

     * `bucket TEXT NOT NULL DEFAULT 'scheduled'`

     * `planned_week_start TEXT NULL` (`YYYY-MM-DD`)

     * `is_top_priority BOOLEAN NOT NULL DEFAULT false`

     * `defer_count INTEGER NOT NULL DEFAULT 0`

   * **قيد `CHECK` موحّد وصارم في Drift وPostgreSQL:**

     ```
     CHECK (
       (bucket = 'scheduled' AND date IS NOT NULL AND planned_week_start IS NULL) OR
       (bucket = 'this_week' AND date IS NULL AND planned_week_start IS NOT NULL) OR
       (bucket IN ('inbox', 'someday') AND date IS NULL AND planned_week_start IS NULL)
     )
     
     ```

   * تحديث `settings` (نوع `int2` على Postgres مع قيود `CHECK` للنطاقات المنطقية):

     * `daily_focus_budget_min` (افتراضي `300`، `>= 30 AND <= 960`)

     * `effective_day_hours` (افتراضي `10`، `>= 1 AND <= 24`)

     * `default_task_estimate_min` (افتراضي `0`، `>= 0 AND <= 180`)

     * `weekly_review_day` (افتراضي `5` — ISO weekday `1..7`، حيث 5 = الجمعة)

   * تحديث `active_timers` (محلي فقط): إضافة `phase TEXT NOT NULL DEFAULT 'focus'`.

   * تحديث الفهارس والـ Triggers: استخدام `DROP INDEX IF EXISTS` / `DROP TRIGGER IF EXISTS` لأي فهرس أو trigger يتغير تعريفه (مثل `idx_tasks_user_date` إلى `(user_id, bucket, date)`).

2. **هجرة آمنة لـ `inbox_items → tasks` (Zero Data Loss):**

   * داخل Transaction واحدة: إدراج صفوف `inbox_items` النشطة (`is_archived = 0 AND deleted_at IS NULL`) في `tasks` بنفس الـ `id` مع `bucket = 'inbox'` و`date = NULL` (`ON CONFLICT(id) DO NOTHING` — بدون استخدام `INSERT OR IGNORE` العام).

   * أرشفة صفوف `inbox_items` **فقط** بشرط `EXISTS (SELECT 1 FROM tasks WHERE tasks.id = inbox_items.id)` وتعليمها `is_synced = 1` مباشرة.

   * **جسر `InboxRepository`:** تحويل `InboxRepository` فوراً داخل `5D-1A-i` ليقرأ ويكتب من `tasks WHERE bucket = 'inbox'` (بما في ذلك إصلاح منع إعادة جدولة عنصر مؤرشف)، وإزالة `inbox_items` من قائمة الـ Push في `SyncEngine`.

   * تحديث Pull/Push Mapping في `SyncEngine` لتشمل كافة أعمدة `tasks` و`settings` الجديدة.

3. **اختبارات `5D-1A-i` الإلزامية:**

   * `SchemaVerifier` من `v4` إلى `v5` + مقارنة `sqlite_master` للتحقق من بقاء كل Triggers الأربعة والـ Indexes.

   * Contract Test لهجرة `inbox_items` (مع اختبار تعارض ID واختبار عدم أرشفة صف فشل نقله واختبار إعادة التشغيل Idempotent).

## المرحلة `5D-1A-ii` — سلوكيات الأوعية وإصلاحات البيانات والمؤقت

1. **قواعد حالات الحافة للمهام (Edge Cases):**

   * **الترقية التلقائية عند الإنجاز أو البومودورو:** إنجاز مهمة أو بدء بومودورو عليها من `inbox` / `someday` / `this_week` يرقّيها تلقائياً داخل Transaction إلى `bucket = 'scheduled'` و`date = logicalToday` قبل الإنجاز أو بدء الجلسة.

   * **وراثة الـ Subtasks:** أي نقل للأب بين الأوعية أو التواريخ ينقل جميع أبنائه (`parent_task_id = parent.id`) بنفس `bucket` و`date` و`planned_week_start` داخل Transaction واحدة.

   * **حماية الأيام المجمّدة ومسار `defer_count`:**

     * نقل مهمة من يوم مفتوح ← `UPDATE` مباشر مع تصفير `is_top_priority`، وزيادة `defer_count + 1` فقط عند التأجيل لتاريخ أحدث أو إلى `this_week` (وليس عند السحب من `inbox`/`someday`).

     * نقل مهمة من يوم مجمّد (`closed_at IS NOT NULL`) ← إنشاء **Carry-Over Copy** (مع الأبناء غير المكتملين) و`defer_count = old.defer_count + 1` دون تعديل اليوم المجمّد.

     * `moveOldOverdueToInbox()` تتبع نفس القاعدة (لا تعديل لليوم المجمّد، ولا فقدان للـ Subtasks).

   * **مهام `this_week` الفائتة:** المهام التي `planned_week_start < currentWeekStart` تُسترجع في استعلام `"متبقي من الأسبوع الماضي"`.

   * **توحيد `watchOverdueCount` مع `watchOverdueTasks`:** اشتقاق العداد والقائمة من نفس شرط الاستبعاد الموحد (المهام المجدولة قبل اليوم وليس لها نسخة حيّة في أي وعاء).

   * **استبعاد الأوعية غير المجدولة:** تصفية كل استعلامات `daily_stats` و`AnalyticsRepository` و`ChallengesRepository` بشرط `bucket = 'scheduled' AND date IS NOT NULL`، وتحديث `SearchScreen` للبحث في كل الأوعية، وإضافة Limit/Pagination لـ `watchProjectTasks()`.

   * **تطبيع أسباب التضييع:** إضافة `WasteReasonHelper.normalizeKey` وتطبيقه في `AnalyticsRepository`، وتحويل استعلام دقة التقدير إلى `SQL SUM/GROUP BY`.

2. **إصلاحات المؤقت والصوت:**

   * حفظ واستعادة `active_timers.phase` (`focus` / `shortBreak` / `longBreak`).

   * تمرير `kind` الصحيح حسب `state.phase` داخل `switchTask()` و`saveRecoveredSession()`.

   * إصلاح `endedAt` في `saveRecoveredSession()` ليأخذ `accumulatedPausedSec` (أو `pausedAt ?? nowUtc`) في الاعتبار، وإضافة سقف/تعديل مدة الاستعادة لوضع `stopwatch` مع تعليمه `was_interrupted = true`.

   * ربط `WhiteNoiseController.stopPlayback()` بحالات `pause` / `finish` / `discard`، وحفظ واستعادة مستوى الصوت الأصلي في `AppAudioService` بعد انتهاء `AudioInterruptionType.duck`.

## المرحلة `5D-1C` — مزامنة Supabase بـ Batched RPC الآمن (قبل تعديل الواجهة)

1. **دالتا PostgreSQL RPC (`SECURITY INVOKER` + `SET search_path = public`):**

   * حصر صلاحية `EXECUTE` على `authenticated` فقط (`REVOKE ALL FROM PUBLIC, anon`)، والتحقق الصريح `auth.uid() IS NOT NULL`، وتجاهل أي `user_id` مرسل في JSON (الربط دائماً بـ `auth.uid()`).

   * التحقق الصارم من إصدار المخطط: `client_schema_version = server_schema_version` (أي عدم تطابق يرفض الدفعة برسالة واضحة `SCHEMA_MISMATCH`).

   * استخدام **`clock_timestamp()`** في Trigger الـ `server_updated_at` بدلاً من `now()` لمنع فجوات الـ Keyset أثناء المعاملات الطويلة.

2. **`sync_push_batch(client_schema_version int, payload jsonb)`:**

   * معالجة الجداول بترتيب FK آمن (والآباء قبل الأبناء في `tasks` و`recurring_tasks`) وبحد أقصى للدفعة وحجم الـ Payload.

   * إرجاع **`applied[]`** و`rejected[]` (متضمناً صف السيرفر المرجعي) و`conflicts[]` لـ `daily_logs`.

   * **تطبيق الرد محلياً بأمان:**

     * للـ `applied`: تعليم `is_synced = 1` فقط بشرط `AND updated_at = ?`.

     * للـ `rejected`: تطبيق صف السيرفر محلياً **فقط** إذا لم يتغير `updated_at` المحلي منذ لحظة الإرسال؛ وإلا يبقى الصف `dirty`.

   * **حماية `daily_logs.notes_text`:** Compare-and-Swap باستخدام `server_updated_at` كـ base؛ عند التعارض يُعاد الصف في `conflicts[]` ليطبّق العميل `NotesMergeHelper.merge` ويعيد الرفع.

   * **حماية `pomodoro_sessions`:** Append-Only صريح على مستوى SQL (منع تعديل المدد أو `started_at` أو إعادة إحياء صف محذوف).

3. **`sync_pull_delta(client_schema_version int, cursors jsonb)`:**

   * سحب بتداخل زمني (`cursor - interval '2 minutes'`) مع dedupe بالـ `id`، وسقف إجمالي للصفوف مع إرجاع `has_more` لكل جدول.

   * حفظ البيانات المسترجعة وتحديث الـ Cursors لكل الجداول بشكل ذري.

4. **إقفال Contract على السيرفر:**

   * التأكد باستعلام SQL أن عدد صفوف `inbox_items` غير المهاجَرة = `0`، ثم قفل `INSERT` و`UPDATE` و`DELETE` على `inbox_items` بـ `false` (مع إبقاء `SELECT` للتشخيص)، وتضييق باقي سياسات RLS إلى `authenticated`.

   * رفع `app_metadata.schema_version` إلى **`4`** كآخر خطوة، وتحديث `SyncEngine.supportedSchemaVersion = 4` مع شرط عدم المساواة الصارمة (`!=`).

## المرحلة `5D-1B` — واجهة الـ 5 تبويبات وإصلاحات الـ UI والـ RTL

1. **هيكل الـ 5 تبويبات (مع إلغاء `MiniTimerWidget` العائم):**

   * **1. `اليوم`:** هيدر مضغوط (تاريخ بصيغة واحدة + نسبة + Streak + صافي التركيز + شارة إجازة بلا بانر مكرر) ← شريط مواعيد اليوم ← قسم `أهم 1–3 مهام` (`is_top_priority` كقاعدة UI تعرض أول 3) ← قائمة مهام اليوم ← شريط أدوات سريع (`ضيّعت وقت` · `ملاحظة مرقّمة`) ← زر `إغلاق اليوم`. إخفاء كارت التقييم عند عدم التقييم.

   * **2. `التخطيط` (بدل البوابة) مع Badge رقمي لعدد الوارد:** شريط الأسبوع الأفقي (`سبت ← جمعة`) + قائمة اليوم المختار + قسم واحد `"غير مخطط"` (يجمع `هذا الأسبوع` و`الوارد` مع طي الفارغ في سطر واحد)، و`لاحقاً (Someday)` و`المتكررة والمواعيد` في تبويب ثانوي علوي.

   * **3. `التركيز ⭐` (في المنتصف):** يفتح `FocusTimerScreen`؛ وأثناء التشغيل يتحول التبويب نفسه إلى حلقة تقدم دائرية حية تعرض الدقائق المتبقية (معزولة بـ `.select`).

   * **4. `الأهداف`:** مفتاح تبديل بين `المشاريع` (مع شاشة تفاصيل المشروع الكاملة) و`التحديات`.

   * **5. `التحليل`:** تجميع مقاييس التركيز ومنع الكروت الفردية وإضافة حالات فراغ واضحة.

   * تحديث اختصارات الديسكتوب إلى `1–5` وتقليص أيقونات Mobile `AppBar` إلى 3 (`المزامنة` · `البحث` · `الإعدادات`) ونقل اللغة والثيم للإعدادات، وحذف `settingsBackToDesignLab`.

2. **نقطة الإضافة الموحدة (`Quick-Add`) والنقل السريع + `Undo`:**

   * نقطة إضافة واحدة (مفتاح `مهمة | موعد Event`؛ حقول الوقت والتكرار تظهر فقط عند اختيار `موعد`). تفتح على العنوان + الوجهة الذكية فقط مع أيقونات اختيارية بالتدرج.

   * إيماءة نقل سريع (`Swipe` أو أيقونة) مع `Undo` موحد (`async/await` + معالجة `FrozenDayException` + استرجاع snapshot كامل + `scheduleInactivitySync`).

   * إتاحة إكمال/عرض الـ Subtasks في شاشات `التخطيط` وتفاصيل `المشاريع`.

3. **إصلاحات التباين والـ BiDi والثيمات المرصودة:**

   * `FocusTimerScreen`: `AnnotatedRegion<SystemUiOverlayStyle.light>` فوق الخلفية الداكنة، رفع تباين أزرار `OutlinedButton.icon` لـ `WCAG AA`، وإزالة `+` المكررة (`+ +5 دقائق`).

   * `design_directions.dart`: إضافة `FloatingActionButtonThemeData(backgroundColor: primary, foregroundColor: onPrimary)` للثيمات الـ 8.

   * `AnalyticsScreen` / `ChallengesScreen` / `app_ar.arb`: إزالة `Directionality.ltr` عن النصوص العربية (`5 د`، `1 س 5 د`) وإضافتها لنطاقات التواريخ (`start → end`)، واستبدال `"مهام ورقية"` بـ `"مهام"` و`"الـ Streak"` بـ `"الأيام المتواصلة"`.

## المراحل التكميلية (`5D-1D` ← `5D-4`)

* **`5D-1D` (اللمسات التفاعلية للمؤقت):**

  * انتقال البوابة الدائرية (`Circular Reveal Portal` عبر `PageRouteBuilder` + `ClipPath` من مركز التبويب الأوسط داخل `RepaintBoundary` مع `FadeTransition` متدرج).

  * عجلة اختيار الدقائق الرأسية (`ListWheelScrollView.useDelegate` داخل `ShaderMask` و`Directionality.ltr` + `HapticFeedback.selectionClick` + دعم الماوس والكيبورد على الديسكتوب) تتحول بـ `AnimatedSwitcher` للعداد الثابت فور التشغيل.

* **`5D-2` (معالج إغلاق اليوم والمراجعة الأسبوعية):**

  * معالج المساء (4 خطوات ≤ 60 ثانية): (1) تصفية المتبقي عبر **Carry-Over** (أو حفظ Snapshot لـ `daily_stats` قبل أي نقل حتى لا تتضخم نسبة اليوم التاريخية) مع **تنبيه التسويف عند `defer_count >= 3`** (`قسّمها` | `لاحقاً` | `احذفها`) ← (2) التقييم والتحديات ← (3) `"جهّز بكرة"` ← (4) تجميد اليوم.

  * المراجعة الأسبوعية يوم الجمعة (مربوطة بـ `weekly_reviews`) وتصفية `"متبقي من الأسبوع الماضي"`.

* **`5D-3` (مؤشر الحمل اليومي — Capacity Bar):**

  * حساب مدة `calendar_events` عبر **Interval Union** (`PomodoroMath.mergeUtcIntervals`) لمنع مضاعفة المواعيد المتداخلة، مع استثناء `day_type = 'off'`.

  * المعادلة المصحّحة: `المتاح = min(daily_focus_budget_min, max(0, effective_day_hours * 60 - مدة_اتحاد_المواعيد))` مع معالجة آمنة عندما `المتاح == 0`، وعرض الشريط الملون أسفل شريط الأسبوع + شارة `(+N بدون تقدير)`.

* **`5D-4` (العرض الشبكي البصري — Visual Calendar Grid):**

  * مفتاح `[ قوائم | شبكة ]` في `التخطيط` (`3 أيام` موبايل / `7 أيام` ديسكتوب) بنمط `Read + Tap-to-Add` للمواعيد مع شريط مهام اليوم بالأعلى.

## اختبارات القبول والـ Unit Tests الإلزامية (تُنفَّذ مع كل مرحلة)

1. **5D-0:** فشل النسخة الاحتياطية يوقف الترقية ويعرض شاشة الخطأ؛ حفظ `notes_text` لا يوقظ `watchCurrentStreak` أو التحليلات؛ `TimerController` لا يُفقد الحالة عند تبديل المستخدم أو التشغيل المبكر.

2. **5D-1A-i:** `SchemaVerifier` (`v4 → v5`) + فحص `sqlite_master` للـ 4 Triggers والـ Indexes؛ Contract Test لهجرة `inbox_items` مع تعارض ID ورفض أرشفة صف لم يُهاجَر؛ رفض أي انتهاك لمصفوفة الـ `CHECK` للأوعية الأربعة.

3. **5D-1A-ii:** إنجاز/بومودورو لمهمة بدون تاريخ يرقّيها لليوم؛ نقل أب بـ Subtasks بين الأوعية الأربعة يحافظ على الشجرة؛ نقل من يوم مجمّد ينشئ Carry Copy بـ `defer_count + 1` دون تعديل اليوم المجمّد؛ تطابق `watchOverdueCount` مع القائمة؛ استعادة المؤقت تحفظ `phase` و`kind` و`endedAt` الصحيح؛ `switchTask` أثناء Break لا يسجلها Focus؛ White Noise يتوقف مع المؤقت ويستعيد صوته بعد Ducking.

4. **5D-1C:** جهازان بساعات مختلفة يتقاربان عبر `applied[]`/`rejected[]`؛ تعديل محلي متزامن أثناء Push لا يُمسح بصف `rejected`؛ تداخل دقيقتين مع `clock_timestamp()` يلتقط صفاً قديماً؛ Compare-and-Swap لـ `notes_text`؛ منع تعديل أو إحياء `pomodoro_sessions`؛ رفض عميل `v3` أو `v5` غير مطابق؛ جهاز offline 45 يوماً لا يحيي صفوفاً محذوفة.

5. **5D-1B ← 5D-4:** صفر طلبات شبكة أثناء `TimerStatus.running`؛ اختبار الـ Undo في يوم مجمّد؛ التحقق من تباين المؤقت واتجاهات BiDi؛ عدم تغير نسبة يوم مغلق بعد إغلاق اليوم في `5D-2`؛ دقة Interval Union لمواعيد متداخلة في `5D-3`؛ صفر overflow في `5D-4`.