import 'package:get/get.dart';

/// Saudi cities synced with `revoi_tech/lib/core/constants/saudi_cities.dart`.
/// Firestore stores `saudi_city_*` keys; UI displays localized labels via `.tr`.
class SaudiCities {
  SaudiCities._();

  static const List<String> translationKeys = [
    'saudi_city_riyadh',
    'saudi_city_jeddah',
    'saudi_city_makkah',
    'saudi_city_madinah',
    'saudi_city_dammam',
    'saudi_city_khobar',
    'saudi_city_dhahran',
    'saudi_city_taif',
    'saudi_city_tabuk',
    'saudi_city_abha',
    'saudi_city_khamis_mushait',
    'saudi_city_buraidah',
    'saudi_city_unaizah',
    'saudi_city_hail',
    'saudi_city_jazan',
    'saudi_city_najran',
    'saudi_city_al_bahah',
    'saudi_city_sakaka',
    'saudi_city_arar',
    'saudi_city_al_jubail',
    'saudi_city_yanbu',
    'saudi_city_qatif',
    'saudi_city_al_ahsa',
    'saudi_city_hofuf',
    'saudi_city_al_mubarraz',
    'saudi_city_ras_tanura',
    'saudi_city_rabigh',
    'saudi_city_qunfudhah',
    'saudi_city_al_khafji',
    'saudi_city_al_kharj',
    'saudi_city_al_qassim',
  ];

  static String? keyFromStored(String? stored) {
    final s = stored?.trim() ?? '';
    if (s.isEmpty) return null;
    if (translationKeys.contains(s)) return s;

    for (final locale in Get.translations.keys) {
      final map = Get.translations[locale];
      if (map == null) continue;
      for (final key in translationKeys) {
        final label = map[key]?.trim();
        if (label != null && label.toLowerCase() == s.toLowerCase()) {
          return key;
        }
      }
    }
    return null;
  }

  static String labelFor(String? stored) {
    final key = keyFromStored(stored);
    if (key != null) return key.tr;
    return stored?.trim() ?? '';
  }

  static String firestoreValue(String? stored) =>
      keyFromStored(stored) ?? stored?.trim() ?? '';

  static bool citiesMatch(String? a, String? b) {
    final ka = keyFromStored(a);
    final kb = keyFromStored(b);
    if (ka != null && kb != null) return ka == kb;
    return (a ?? '').trim().toLowerCase() == (b ?? '').trim().toLowerCase();
  }
}
