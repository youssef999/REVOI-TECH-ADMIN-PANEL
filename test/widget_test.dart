import 'package:flutter_test/flutter_test.dart';
import 'package:revo_dashboard/core/constants/saudi_cities.dart';

void main() {
  test('SaudiCities contains Riyadh key', () {
    expect(SaudiCities.translationKeys, contains('saudi_city_riyadh'));
  });
}
