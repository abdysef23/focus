# خطة المرحلة 5D (النسخة النهائية v2 — مضبوطة على الكود الفعلي)

> **تعليمات إلزامية للـ AI Coding Agent:**
> 1. **السياق الفعلي للمشروع:**
>    * المراحل 1–4 و**5A** و**5B** وإصلاحات P0/P1 الأساسية مبنية فعلياً في الكود.
>    * إصدار قاعدة Drift المحلية الحالي هو **`schemaVersion = 4`** (`lib/data/local/database.dart`) ← يُرقّى في هذه المرحلة إلى **`5`**.
>    * إصدار مزامنة Supabase الحالي هو **`supportedSchemaVersion = 3`** (`lib/data/sync/sync_service.dart` وجدول `app_metadata`) ← يُرقّى إلى **`4`**.
>    * المرحلة **5C مؤجَّلة تماماً** ولا يُبنى منها أي جزء.
> 2. **التنفيذ المرحلي الصارم:** تُقسَّم المرحلة إلى 7 خطوات صغيرة ومعزولة (`5D-1A` ← `5D-1B` ← `5D-1C` ← `5D-1D` ← `5D-2` ← `5D-3` ← `5D-4`).
>    * **نفّذ المرحلة `5D-1A` فقط الآن**، واجتز `flutter analyze` والـ Unit Tests الخاصة بها، ثم **توقف تماماً** قبل الانتقال لـ `5D-1B`.
> 3. **حماية البيانات قبل أي Migration:** نفّذ نسخة احتياطية محلية تلقائية عبر `LocalBackupService` (JSON.gz + SQLite بعد `PRAGMA wal_checkpoint(TRUNCATE)`) قبل تعديل أي جدول، وتأكد أن كل Migration قابل لإعادة التشغيل بأمان (Idempotent).
> 4. **قواعد الثبات (Strict Invariants):**
>    * لا تكسر حسابات المهام الورقية (Leaf-only math)، تجميد اليوم (`closed_at`)، الـ Carry-Over، أو **صفر طلبات شبكة أثناء تشغيل المؤقت**.
>    * لا تُنشئ أي موديول خاص بـ "الصلوات"؛ ما ظهر في لقطات الشاشة مجرد مهمة عادية أضافها المستخدم.
>    * حافظ على التوقيت بـ **UTC خالص** (`epochSeconds`) لمنع أي عطب مع التوقيت الصيفي/الشتوي (DST) أو سبات الجهاز.

---

## 1. إصلاحات الأداء والأخطاء المرصودة في الكود الحالي (تُدمج ضمن `5D-1A` و`5D-1B`)

### أ. إصلاحات البيانات والأداء (ضمن `5D-1A`)
1. **تطبيع أسباب تضييع الوقت التاريخية (`lib/core/utils/waste_reason_helper.dart` و`analytics_repository.dart`):**
   * إضافة دالة `WasteReasonHelper.normalizeKey(String raw)` تُطبّع القيم التاريخية المخزنة بالعربية/الإنجليزية (مثل `'أخرى'` / `'Other'` ← `'other'`، `'تليجرام'` ← `'telegram'`) واستخدامها عند تجميع `topWasteReasons` في `AnalyticsRepository` لمنع انقسام السبب الواحد لصفّين.
2. **تحسين استعلام دقة التقدير في `AnalyticsRepository.loadPeriodAnalytics` (`lib/data/repositories/analytics_repository.dart`):**
   * استبدال جلب كافة صفوف `periodAllTasks` إلى الذاكرة باستعلام SQL تجميعي (`SELECT project_id, SUM(estimated_minutes) ... GROUP BY project_id`) مع استبعاد المهام الأب التي لها subtasks وتصفية `bucket = 'scheduled'`.
3. **تنظيف الملفات المتروكة:** حذف الملفين الفارغين (`0 bytes`): `lib/features/part1_logic.txt` و`lib/features/part2_ui.txt`.

### ب. إصلاحات الواجهة والـ BiDi والأداء (ضمن `5D-1B`)
1. **منع جدولة `addPostFrameCallback` في كل `build()` (`lib/features/today/today_screen.dart`):**
   * استدعاء `_ensureInitialized(todayDate)` فقط عندما `todayDate != _initializedDate` بدلاً من جدولة callback فارغ مع كل Rebuild للشاشة.
2. **شاشة مؤقت التركيز (`lib/features/timer/focus_timer_screen.dart`):**
   * تغليف الشاشة بـ `AnnotatedRegion<SystemUiOverlayStyle>` يفرض `SystemUiOverlayStyle.light` عندما `hasBackdrop == true` لجعل الساعة والبطارية مقروءة.
   * ضبط `style` لأزرار `OutlinedButton.icon` (`+5 دقائق` و`إنهاء وحفظ`) عند `hasBackdrop == true` بلون أبيض/نعناعي فاتح يحقق تباين `WCAG AA` (مع حد أبيض شفاف).
   * إزالة علامة `+` المكررة في زر التمديد (تظهر `+ +5 دقائق` بسبب `Icon(Icons.add_rounded)` مع نص يبدأ بـ `+5`).
3. **إصلاحات الـ BiDi/RTL في التحليلات والتحديات (`analytics_screen.dart` و`challenges_screen.dart`):**
   * **إزالة** `Directionality(textDirection: TextDirection.ltr)` عن النصوص العربية المترجمة داخل `_ProjectDonutSection` (التي عكستها إلى `د 5`) وداخل `_UnifiedGanttSection` (التي عكستها إلى `س 5 د 1`).
   * **إضافة** `Directionality(textDirection: TextDirection.ltr)` حول نطاقات التواريخ الرقمية (`$startDate → $endDate`) في `analytics_screen.dart` و`challenges_screen.dart` لمنع عكس اتجاه السهم في RTL.
   * ضبط محاذاة محور الساعات `00:00 .. 24:00` في `_UnifiedGanttSection` واستبدال شرطة `—` الصماء بحالة فراغ واضحة عند عدم وجود بيانات.
4. **ثيم الأزرار العائمة (`lib/core/theme/design_directions.dart`):**
   * إضافة `floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: primary, foregroundColor: onPrimary)` داخل `buildTheme` لإنهاء مشكلة زر `+ تحدّ جديد` الرمادي الباهت عبر الثيمات الـ 8.
5. **تنظيف النصوص والترجمة (`app_ar.arb` / `app_en.arb` و`settings_screen.dart`):**
   * استبدال `"مهام ورقية"` في `todayTasksSummary` بـ `"مهام"`.
   * تعريب `"الـ Streak"` في `todayOffDayBanner` لتطابق `"الأيام المتواصلة"`.
   * حذف زر `settingsBackToDesignLab` المتبقي في أسفل `lib/features/settings/settings_screen.dart`.

---

## 2. هيكل التنقل الجديد (5-Tab Architecture with Center Focus)

يُستبدل شريط الـ 4 تبويبات في `lib/features/shell/app_shell.dart` بـ **5 تبويبات متوازنة**، مع **إزالة `MiniTimerWidget` العائم نهائياً** من فوق الشاشات:

| الترتيب (RTL) | التبويب | الدور الأساسي | المحتوى الداخلي |
| :--- | :--- | :--- | :--- |
| **1 (يمين)** | **اليوم (Today)** | التنفيذ والمتابعة اللحظية | • **هيدر مضغوط (سطران):** التاريخ بصيغة واحدة + حلقة النسبة + `Streak` + `صافي التركيز` (وشارة `إجازة` مدمجة دون بانر ثانٍ مكرر).<br>• **شريط مواعيد اليوم:** أحداث `calendar_events` لليوم (يختفي تلقائياً إذا فارغاً).<br>• **أهم 1–3 مهام (`Top Focus`):** مثبّتة في الأعلى بشارة نجمة.<br>• **قائمة مهام اليوم** + قسم المتأخر (قابل للطي).<br>• **شريط وصول سريع (صف واحد):** `ضيّعت وقت` · `الملاحظات المرقّمة` (مفتوحة الوصول طول اليوم).<br>• **زر `إغلاق اليوم` في الأسفل:** يفتح معالج المساء (في `5D-2`). |
| **2** | **التخطيط (Plan)** | إدارة المهام والأحداث *(مع Badge لعدد الوارد)* | • **الافتراضي المبسّط:** شريط الأسبوع الأفقي (`سبت ← جمعة`) + قائمة اليوم المختار (مواعيد ثم مهام) + قسم واحد `"غير مخطط"` يجمع `هذا الأسبوع` و`الوارد` (ويُطوى الفارغ في سطر واحد).<br>• **تبويب/قائمة ثانوية علوية:** `لاحقاً (Someday)` · `المتكررة والمواعيد`.<br>• يظهر **Badge رقمي صغير** على أيقونة `التخطيط` بعدد مهام `الوارد` (يختفي عند `0`).<br>• في `5D-4`: مفتاح تبديل علوي `[ قوائم | شبكة ]`. |
| **3 (الوسط ⭐)** | **التركيز (Focus)** | بوابة المؤقت المحورية | • النقر يفتح `FocusTimerScreen` مباشرة.<br>• أثناء وجود جلسة نشطة، تتحول أيقونة التبويب الأوسط نفسه إلى **معاينة دائرية مصغّرة + حلقة تقدم حية + الدقائق المتبقية** (معزولة بـ Riverpod `.select`). |
| **4** | **الأهداف (Goals)** | المشاريع والتحديات | • مفتاح تبديل علوي (`SegmentedButton`) بين **`المشاريع`** و**`التحديات`**.<br>• صفحة تفاصيل المشروع تعرض: شريط التقدم + ساعات التركيز الفعلية مقابل المقدّرة + مهامه مقسّمة (`مجدولة` / `غير مجدولة` / `مكتملة`) + إضافة مهمة مربوطة بالمشروع. |
| **5 (يسار)** | **التحليل (Analytics)** | قراءة الأداء | • الإحصائيات المدمجة (منع كروت الأرملة الفردية) + المخطط الزمني الموحد + دقة التقدير + لصوص الوقت + خريطة الإنتاجية. |

* **تنظيف الشريط العلوي (Top App Bar):** تقليل الأيقونات إلى **3 فقط** (`المزامنة` · `البحث` · `الإعدادات`) ونقل تبديل اللغة والوضع الليلي/الثيم إلى داخل الإعدادات حتى لا يُقَص عنوان التطبيق (`محاسبة النف...`).
* **اختصارات الديسكتوب وTWM:** تحديث الاختصارات إلى `1–5`، وإبقاء `Compact Tile Mode` (`< 450px`) يعرض `المؤقت` و`المهام` بدون Overflow.

---

## 3. النطاق المرحلي التفصيلي (`5D-1A` ← `5D-4`)

### 🟢 المرحلة `5D-1A` — طبقة البيانات والـ Migration فقط *(يُنفَّذ الآن فقط — بدون تغيير الـ UI)*
1. **ترقية Drift `v4 → v5` وSupabase `v3 → v4`** حسب المواصفات الدقيقة في القسم 4 أدناه (بما فيها `TableMigration` لجعل `tasks.date` يقبل `NULL` وإضافة `CHECK` constraints).
2. **هجرة `inbox_items` ← `tasks` بأمان** (مع الاحتفاظ بنفس `id` وتجميد `inbox_items`).
3. **تنفيذ قواعد حالات الحافة (Edge Cases) في `TodayRepository` و`TimerController`:**
   * **إنجاز أو تشغيل بومودورو لمهمة بدون تاريخ (`inbox` / `someday` / `this_week`):** تُرقّى تلقائياً إلى `bucket = 'scheduled'` و`date = logicalToday` قبل الإنجاز أو بدء الجلسة، ثم يُعاد حساب `daily_stats`.
   * **مهام `this_week` المنتهي أسبوعها (`planned_week_start < currentWeekStart`):** إضافة استعلام `watchLastWeekLeftoverTasks(currentWeekStart)` لعرضها في قسم `"من الأسبوع الماضي"`.
   * **قاعدة `defer_count` الصارمة:** يزيد `+1` فقط عند نقل مهمة من يوم مجدول (`scheduled`) إلى تاريخ أحدث أو إلى `this_week` أو عبر `Carry Over`. السحب من `inbox` أو `someday` إلى `this_week` أو `scheduled` **لا يزوّد** `defer_count`.
4. **تحديث الاستعلامات المتأثرة:**
   * تصفية كافة استعلامات `daily_stats`، `AnalyticsRepository`، `watchCurrentStreak`، والمتأخرات بشرط `bucket = 'scheduled' AND date IS NOT NULL`.
   * تحديث `SearchScreen` للبحث داخل `tasks` عبر كافة الأوعية (`scheduled`, `this_week`, `inbox`, `someday`) مع عرض شارة الوعاء بدلاً من البحث في `inbox_items`.
   * تحديث `_pushTasks` في `sync_service.dart` للترتيب بـ `date ASC NULLS LAST` مع تضمين الأعمدة الجديدة.
5. **تطبيق إصلاحات القسم 1-أ** (تطبيع `WasteReasonHelper`، استعلام التقدير المجمّع، وحذف الملفين الفارغين) + كتابة واجتياز **Unit Tests `5D-1A`**.

---

### 🟢 المرحلة `5D-1B` — الواجهة الجديدة (5 تبويبات) وإصلاحات الـ UI/RTL *(بعد اختبار `5D-1A`)*
1. تطبيق شريط الـ **5 تبويبات** في `AppShell` وحذف `MiniTimerWidget` العائم، وتقليص أيقونات الـ AppBar إلى 3.
2. تطبيق كافة إصلاحات الـ UI والتباين والـ BiDi المذكورة في القسم 1-ب.
3. إعادة بناء تبويب **`اليوم`**: هيدر مضغوط، قسم **أهم 1–3 مهام** (يُفرض الحد الأقصى 3 في الواجهة فقط؛ لو زادت بعد مزامنة جهازين تُعرض أول 3)، توحيد نقطة الإضافة، إخفاء بطاقة التقييم عند عدم التقييم، وشريط سريع لـ `ضيّعت وقت` و`الملاحظات المرقّمة`.
4. بناء تبويب **`التخطيط`** (بدل البوابة) بالتصميم المبسّط + **Badge الوارد** على أيقونة التبويب + قسم `"من الأسبوع الماضي"` + طي الأقسام الفارغة في سطر واحد.
5. بناء تبويب **`الأهداف`** (دمج `المشاريع` و`التحديات` + شاشة تفاصيل المشروع).
6. **نافذة الإضافة السريعة الموحّدة (Progressive Disclosure Quick-Add):**
   * مفتاح تبديل علوي صغير: `مهمة` | `موعد Event`.
   * في وضع `مهمة`: تفتح على **العنوان + الوجهة الافتراضية الذكية** فقط، وبقية الخصائص (`📅 تاريخ/وعاء` · `📁 مشروع` · `⏱️ تقدير` · `⭐ أهم 3`) مخفية خلف شريط أيقونات خفيف.
   * في وضع `موعد Event`: تظهر حقول وقت البداية والنهاية وأيام التكرار فقط عند التبديل لهذا الوضع.
7. **إيماءة النقل السريع + `تراجع (Undo)`:** Swipe أو أيقونة نقل على بطاقة المهمة تنقلها فوراً (`اليوم` / `غداً` / `هذا الأسبوع` / `تاريخ مخصص` / `لاحقاً` / `الوارد` / `مشروع`) مع **Snackbar + زر `تراجع (Undo)`** لمدة 4 ثوانٍ بدلاً من رسائل التأكيد.

---

### 🟢 المرحلة `5D-1C` — مزامنة Supabase بـ Batched RPC الآمن *(بعد اختبار `5D-1B`)*
* تنفيذ دالتين PostgreSQL RPC (`sync_push_batch` و`sync_pull_delta`) وفق قواعد حماية البيانات في القسم 5 أدناه لتقليص دورة المزامنة من ~24 طلب HTTP إلى **1–2 طلب فقط** على Supabase Free Tier، مع حماية `daily_logs.notes_text` والـ Append-Only لـ `pomodoro_sessions`.

---

### 🟢 المرحلة `5D-1D` — التفاعلات البصرية لشاشة المؤقت *(بعد اختبار `5D-1C`)*
1. **انتقال البوابة الدائرية (`Circular Reveal Portal Transition`):**
   * ربط التبويب الأوسط (`التركيز`) بـ `GlobalKey` لحساب مركزه الدقيق (`Offset`).
   * فتح `FocusTimerScreen` عبر `PageRouteBuilder` مخصص (`opaque: false`، فتح `380ms` بـ `Curves.easeOutCubic`، إغلاق `320ms` بـ `Curves.easeInCubic`) يستخدم `ClipPath` دائري يتمدد من مركز التبويب (`26px`) إلى `hypot(width, height)`، مع إبقاء خلفية المؤقت ثابتة داخل `RepaintBoundary` وتدرج `FadeTransition` لعناصر المؤقت.
2. **عجلة اختيار الدقائق داخل الحلقة (`Vertical Wheel Duration Picker`):**
   * في وضع `Countdown` وحالة `Idle`: عرض `ListWheelScrollView.useDelegate` (`1..180` دقيقة بصيغة `MM:00` داخل `Directionality.ltr` و`ShaderMask` عمودي للتلاشي الناعم) مع `HapticFeedback.selectionClick()` على Android ودعم Mouse Wheel و`↑/↓` على Windows/Linux.
   * التحول عبر `AnimatedSwitcher` (`200ms`) إلى نص العدّ الثابت لحظة الضغط على "ابدأ التركيز".

---

### 🔵 المرحلة `5D-2` — طقوس المحاسبة الذكية ومضاد التسويف *(بعد اختبار `5D-1D`)*
1. **معالج `إغلاق اليوم` (Evening Review Wizard — ≤ 60 ثانية):**
   * الخطوة 1: تصفية المهام المتبقية (`ترحيل لبكرة` / `هذا الأسبوع` / `لاحقاً` / `حذف`).
   * **مضاد التسويف (`defer_count >= 3`):** شارة تنبيه واضحة تعرض 3 قرارات: **`قسّمها لمهام فرعية`** | **`انقلها لـ لاحقاً`** | **`احذفها`** (مع خيار تجاوز مرة واحدة).
   * الخطوة 2: تقييم `الإنتاجية` و`حفظ الوقت` + `أحسن حاجة النهارده` + تقييم سريع للتحديات النشطة.
   * الخطوة 3 (**جهّز بكرة**): عرض مواعيد الغد الثابتة + سحب مهام من `هذا الأسبوع` أو `الوارد` للغد.
   * الخطوة 4: تجميد اليوم (`closed_at`) وتحديث `daily_stats`.
2. **المراجعة الأسبوعية الخفيفة (Weekly Review):** بطاقة تذكير يوم الجمعة (`weekly_review_day`) تفتح معالجاً من 3 خطوات (ملخص الأسبوع ← تصفية `"من الأسبوع الماضي"` والوارد ← اختيار نية الأسبوع الجديد) وتحفظ النتيجة في `weekly_reviews`.

---

### 🟣 المرحلة `5D-3` — مؤشر الحمل اليومي وموازنة الجهد *(بعد اختبار `5D-2`)*
1. **المعادلة المصحّحة (منع تشويه المواعيد لميزانية التركيز):**
   * `الوقت_المتاح_للمهام = min(daily_focus_budget_min, max(0, effective_day_hours * 60 - إجمالي_دقائق_calendar_events_لليوم))`
   * الافتراضيات في `settings`: `daily_focus_budget_min = 300` (5 ساعات)، `effective_day_hours = 10` (10 ساعات)، `default_task_estimate_min = 0`.
   * `الحمل_المجدول = SUM(estimated_minutes للمهام الورقية المجدولة في ذلك اليوم)` (مع استبدال القيم `0` بـ `default_task_estimate_min` فقط إذا فعّله المستخدم).
2. **العرض البصري:** شريط تقدم رفيع أسفل كل يوم في شريط الأسبوع وخطوة `"جهّز بكرة"` (`≤80%` أخضر، `81%–100%` كهرماني، `>100%` أحمر) + شارة `(+N بدون تقدير)` عند وجود مهام بلا تقدير و`default_task_estimate_min == 0`.

---

### ⚪ المرحلة `5D-4` — العرض الشبكي البصري (`Visual Calendar Grid` — المرحلة الأخيرة)
* مفتاح تبديل في أعلى `التخطيط`: **`[ قوائم | شبكة ]`**.
* الافتراضي على الموبايل **3 أيام** (مع خيار `يوم` | `3 أيام` | `أسبوع`)، وعلى Windows/Linux **7 أيام**.
* بنية **`Read + Tap-to-Add`** فقط (بدون سحب وتحجيم معقد): شريط علوي لمهام اليوم المجدولة + شبكة ساعات (`06:00 → 24:00`) لبلوكات `calendar_events`، والنقر على ساعة فارغة يفتح Quick-Add مضبوطاً على `موعد Event`.

---

## 4. مواصفات قاعدة البيانات والـ Migration (`Drift v4 → v5` & `Supabase v3 → v4`)

### أ. تعديلات Drift (`lib/data/local/database.dart`)
* رفع `schemaVersion` من **`4` إلى `5`**.
* في `onUpgrade` (`if (from < 5)`):
  1. إعادة بناء جدول `tasks` عبر **`m.alterTable(TableMigration(tasks, ...))`** لجعل `date` يقبل **`NULL`** وإضافة الأعمدة التالية مع قيم افتراضية آمنة:
     * `bucket` (`TEXT NOT NULL DEFAULT 'scheduled'`)
     * `planned_week_start` (`TEXT NULL`)
     * `is_top_priority` (`INTEGER NOT NULL DEFAULT 0`)
     * `defer_count` (`INTEGER NOT NULL DEFAULT 0`)
  2. إضافة قيود `CHECK` على جدول `tasks`:
     * `CHECK (bucket IN ('scheduled', 'this_week', 'inbox', 'someday'))`
     * `CHECK ((bucket != 'scheduled') OR (date IS NOT NULL))`
     * `CHECK ((bucket != 'this_week') OR (planned_week_start IS NOT NULL))`
  3. إضافة أعمدة `settings`:
     * `daily_focus_budget_min` (`INTEGER NOT NULL DEFAULT 300`)
     * `effective_day_hours` (`INTEGER NOT NULL DEFAULT 10`)
     * `default_task_estimate_min` (`INTEGER NOT NULL DEFAULT 0`)
     * `weekly_review_day` (`INTEGER NOT NULL DEFAULT 5`)
  4. **هجرة `inbox_items` ← `tasks` (Idempotent):**
     * `INSERT OR IGNORE INTO tasks (id, user_id, title, date, bucket, project_id, estimated_minutes, priority, note, created_at, updated_at, server_updated_at, deleted_at, is_synced) SELECT id, user_id, title, NULL, 'inbox', project_id, estimated_minutes, priority, note, created_at, updated_at, server_updated_at, deleted_at, 0 FROM inbox_items WHERE is_archived = 0 AND deleted_at IS NULL;`
     * تعليم الصفوف المهاجَرة في `inbox_items` بـ `is_archived = 1`.
  5. إضافة فهرس: `CREATE INDEX IF NOT EXISTS idx_tasks_user_bucket_date ON tasks (user_id, bucket, date);`.

### ب. تعديلات Supabase PostgreSQL (`v3 → v4`)
* `ALTER TABLE public.tasks ALTER COLUMN date DROP NOT NULL;`
* إضافة أعمدة `tasks`: `bucket text NOT NULL DEFAULT 'scheduled'`, `planned_week_start text NULL`, `is_top_priority bool NOT NULL DEFAULT false`, `defer_count int2 NOT NULL DEFAULT 0` مع نفس قيود الـ `CHECK` وفهرس `(user_id, bucket, date)` وفهرس `(user_id, server_updated_at, id)` لكل الجداول المتزامنة.
* إضافة أعمدة `settings` بنوع `int2`: `daily_focus_budget_min`, `effective_day_hours`, `default_task_estimate_min`, `weekly_review_day`.
* هجرة صفوف `inbox_items` غير المؤرشفة إلى `tasks` (`ON CONFLICT (id) DO NOTHING`) ثم قفل الكتابة على `inbox_items` بتعديل سياستي `INSERT` و`UPDATE` إلى `WITH CHECK (false)` (لمنع أي جهاز قديم من الكتابة فيه).
* رفع `app_metadata.schema_version` إلى **`4`** وتحديث `SyncEngine.supportedSchemaVersion = 4`.

---

## 5. مواصفات مزامنة الـ RPC الآمنة (ضمن `5D-1C`)

1. **`sync_push_batch(client_schema_version int, payload jsonb) RETURNS jsonb`:**
   * يتحقق أولاً من `client_schema_version >= app_metadata.schema_version` وإلا يرفع خطأ `SCHEMA_OUTDATED`.
   * ينفّذ الـ Upserts داخل Transaction واحدة بـ `user_id = (select auth.uid())`.
   * **حماية LWW:** لكل جدول عادي (`settings`, `projects`, `recurring_tasks`, `tasks`, `challenges`, `challenge_logs`, `weekly_reviews`, `time_waste_entries`, `calendar_events`)، يكون التحديث مشروطاً بـ **`WHERE EXCLUDED.updated_at > tbl.updated_at`** حتى لا يمسح جهاز متأخر تعديلاً أحدث.
   * **حماية `daily_logs.notes_text`:** إذا كان السجل موجوداً على السيرفر بـ `updated_at` أحدث أو مختلف عن `base_updated_at` المرسل، لا يُكتب فوقه؛ بل يُرجَع صف السيرفر في مصفوفة `conflicts` ضمن رد الـ RPC، فيشغّل العميل `NotesMergeHelper.merge` ويعيد رفعه.
   * **حماية `pomodoro_sessions`:** تظل Append-Only (إدراج جديد أو تحديث `deleted_at` فقط).
   * مراعاة تحويل أنواع مصفوفات Postgres بدقة (`_text` لـ `extracted_tags` و`_int2` لـ `days_of_week`).
2. **`sync_pull_delta(client_schema_version int, cursors jsonb, page_limit int DEFAULT 500) RETURNS jsonb`:**
   * يرجع التغييرات الجديدة لكل الجداول في طلب HTTP واحد باستخدام Keyset Pagination `(server_updated_at, id)` مع `(select auth.uid()) = user_id`.
3. تضييق سياسات RLS اختيارياً من `public` إلى `authenticated`، واستدعاء الـ RPC مباشرة من Flutter (دون Edge Functions لتجنب مضاعفة الـ Egress).

---

## 6. اختبارات القبول والـ Unit Tests الإلزامية

* **اختبارات `5D-1A` (قبل التوقف وتسليم الخطوة):**
  * هجرة `Drift v4 → v5` على قاعدة بيانات تحتوي صفوف `tasks` و`inbox_items` (مع إعادة تشغيل الهجرة للتأكد من Idempotency، وفحص قيود `CHECK`).
  * استبعاد `this_week` و`inbox` و`someday` تماماً من `daily_stats` ونسب الإنجاز.
  * إنجاز أو بدء بومودورو لمهمة بدون تاريخ يرقّيها لـ `scheduled` بتاريخ `logicalToday` ويحدّث `daily_stats`.
  * نقل مهمة لها `subtasks` بين `اليوم` ← `لاحقاً` ← `غداً` يحتفظ بكل الفروع وجلسات التركيز.
  * `defer_count` يزيد فقط عند التأجيل من يوم مجدول، ومهام `this_week` القديمة تظهر في `watchLastWeekLeftoverTasks`.
  * البحث (`SearchScreen`) يعثر على مهام كل الأوعية الجديدة، وتطبيع `WasteReasonHelper` يدمج `'أخرى'` مع `'other'`.
* **اختبارات `5D-1B`:** شاشة `اليوم` تعرض المهام فور الفتح، لا مؤقت عائم، Badge الوارد يعمل، حد الـ 3 أولويات في الـ UI يعمل حتى لو زادت الصفوف، `Undo` يعمل للنقل والحذف، وكل إصلاحات التباين والـ BiDi سليمة في AR/EN والوضعين الفاتح والداكن.
* **اختبارات `5D-1C`:** رفض عميل `schema_version < 4`، عدم مسح تعديل أحدث في `sync_push_batch`، دمج تعارض `daily_logs.notes_text` عبر `conflicts`، ومنع الكتابة في `inbox_items`.
* **اختبارات `5D-1D`:** سلاسة انتقال `Circular Reveal` و`Wheel Picker` مع صفر Rebuild خارج الحلقة أثناء العدّ.
* **اختبارات `5D-2` و`5D-3` و`5D-4`:** تنبيه التسويف عند `defer_count >= 3`، حفظ `weekly_reviews`، دقة معادلة الحمل المصحّحة مع محاضرة 4 ساعات، وعرض الشبكة `3 أيام` موبايل / `7 أيام` ديسكتوب بدون Overflow.