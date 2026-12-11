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

  static String localizedLabel(AppLocalizations l10n, String reasonOrKey) {
    return switch (reasonOrKey) {
      'telegram' => l10n.wasteReasonTelegram,
      'whatsapp' => l10n.wasteReasonWhatsapp,
      'youtube' => l10n.wasteReasonYoutube,
      'browsing' => l10n.wasteReasonSocial,
      'daydreaming' => l10n.wasteReasonDaydreaming,
      'other' => l10n.wasteReasonOther,
      _ => reasonOrKey,
    };
  }
}
