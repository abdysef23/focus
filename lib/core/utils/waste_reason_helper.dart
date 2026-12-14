import '../../l10n/app_localizations.dart';

abstract final class WasteReasonHelper {
  static const List<String> presetKeys = [
    'telegram',
    'whatsapp',
    'youtube',
    'browsing',
    'daydreaming',
    'other',
  ];

  static const Map<String, String> _aliases = {
    'telegram': 'telegram',
    'تيليجرام': 'telegram',
    'تليجرام': 'telegram',
    'whatsapp': 'whatsapp',
    'واتساب': 'whatsapp',
    'واتس': 'whatsapp',
    'youtube': 'youtube',
    'يوتيوب': 'youtube',
    'browsing': 'browsing',
    'social': 'browsing',
    'social media': 'browsing',
    'تصفح': 'browsing',
    'التصفح': 'browsing',
    'سوشيال': 'browsing',
    'سوشيال ميديا': 'browsing',
    'daydreaming': 'daydreaming',
    'سرحان': 'daydreaming',
    'تشتت': 'daydreaming',
    'other': 'other',
    'أخرى': 'other',
    'اخرى': 'other',
    'غير ذلك': 'other',
  };

  /// Normalizes free-text or localized waste reason strings into a canonical key
  /// so equivalent reasons collapse into a single analytics bucket.
  static String normalizeKey(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
    if (cleaned.isEmpty) return 'other';
    return _aliases[cleaned] ?? cleaned;
  }

  static String localizedLabel(AppLocalizations l10n, String reasonOrKey) {
    final key = normalizeKey(reasonOrKey);
    return switch (key) {
      'telegram' => l10n.wasteReasonTelegram,
      'whatsapp' => l10n.wasteReasonWhatsapp,
      'youtube' => l10n.wasteReasonYoutube,
      'browsing' => l10n.wasteReasonSocial,
      'daydreaming' => l10n.wasteReasonDaydreaming,
      'other' => l10n.wasteReasonOther,
      _ => reasonOrKey.trim().isEmpty ? l10n.wasteReasonOther : reasonOrKey.trim(),
    };
  }
}
