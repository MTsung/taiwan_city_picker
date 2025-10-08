import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_city_picker/src/data_service.dart';
import 'package:taiwan_city_picker/src/models/selected_county.dart';
import 'package:taiwan_city_picker/src/models/selected_district.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TaiwanCityModel', () {
    test('should load and parse real data from assets', () {
      final cities = DataService().loadData();

      expect(cities.isNotEmpty, true);
      expect(cities.length, 368);

      final firstCity = cities.first;
      expect(firstCity.townId, isA<String>());
      expect(firstCity.countyName, isA<String>());
      expect(firstCity.townName, isA<String>());
      expect(firstCity.townEng, isA<String>());
      expect(firstCity.zipCode, isA<int>());
      expect(firstCity.centerLongitude, isA<double>());
      expect(firstCity.centerLatitude, isA<double>());
    });

    test('should have valid data structure', () {
      final cities = DataService().loadData();

      for (final city in cities.take(10)) {
        expect(city.townId.isNotEmpty, true);
        expect(city.countyName.isNotEmpty, true);
        expect(city.townName.isNotEmpty, true);
        expect(city.townEng.isNotEmpty, true);
        expect(city.zipCode, greaterThan(0));
        expect(city.centerLongitude, isA<double>());
        expect(city.centerLatitude, isA<double>());
      }
    });

    test('should contain expected counties', () {
      final cities = DataService().loadData();
      final countyNames = cities.map((city) => city.countyName).toSet();

      expect(countyNames.contains('臺北市'), true);
      expect(countyNames.contains('新北市'), true);
      expect(countyNames.contains('桃園市'), true);
      expect(countyNames.contains('臺中市'), true);
      expect(countyNames.contains('臺南市'), true);
      expect(countyNames.contains('高雄市'), true);
    });

    test('should have valid zip codes', () {
      final cities = DataService().loadData();

      for (final city in cities) {
        expect(city.zipCode, greaterThanOrEqualTo(100));
        expect(city.zipCode, lessThanOrEqualTo(999));
      }
    });

    test('should have valid coordinates', () {
      final cities = DataService().loadData();

      for (final city in cities.take(50)) {
        expect(city.centerLatitude, greaterThan(21.0));
        expect(city.centerLatitude, lessThan(26.5));
        expect(city.centerLongitude, greaterThan(119.0));
        expect(city.centerLongitude, lessThan(122.5));
      }
    });
  });

  group('SelectedCounty', () {
    test('should create SelectedCounty with correct properties', () {
      const selectedCounty = SelectedCounty(
        name: '臺北市',
        code: '63000',
        id: '63000',
      );

      expect(selectedCounty.name, '臺北市');
      expect(selectedCounty.code, '63000');
      expect(selectedCounty.id, '63000');
    });

    test('should have correct toString representation', () {
      const selectedCounty = SelectedCounty(
        name: '臺北市',
        code: '63000',
        id: '63000',
      );

      final stringRepresentation = selectedCounty.toString();

      expect(stringRepresentation.contains('SelectedCounty'), true);
      expect(stringRepresentation.contains('臺北市'), true);
      expect(stringRepresentation.contains('63000'), true);
    });
  });

  group('SelectedDistrict', () {
    test('should create SelectedDistrict with correct properties', () {
      const selectedDistrict = SelectedDistrict(
        name: '信義區',
        code: '110',
        id: '6300063',
        zipCode: 110,
      );

      expect(selectedDistrict.name, '信義區');
      expect(selectedDistrict.code, '110');
      expect(selectedDistrict.id, '6300063');
      expect(selectedDistrict.zipCode, 110);
    });

    test('should have correct toString representation', () {
      const selectedDistrict = SelectedDistrict(
        name: '信義區',
        code: '110',
        id: '6300063',
        zipCode: 110,
      );

      final stringRepresentation = selectedDistrict.toString();

      expect(stringRepresentation.contains('SelectedDistrict'), true);
      expect(stringRepresentation.contains('信義區'), true);
      expect(stringRepresentation.contains('110'), true);
    });
  });

  group('DataService', () {
    test('should load data consistently', () {
      final dataService1 = DataService();
      final dataService2 = DataService();

      final cities1 = dataService1.loadData();
      final cities2 = dataService2.loadData();

      expect(cities1.length, cities2.length);
      expect(cities1.first.townId, cities2.first.townId);
    });

    test('should filter by whitelist zip codes', () {
      final cities = DataService().loadData();
      final whitelistZipCodes = [238, 333, 244];

      final filteredCities = cities
          .where((city) => whitelistZipCodes.contains(city.zipCode))
          .toList();

      expect(filteredCities.isNotEmpty, true);
      for (final city in filteredCities) {
        expect(whitelistZipCodes.contains(city.zipCode), true);
      }
    });

    test('should filter by blacklist county codes', () {
      final cities = DataService().loadData();
      final blacklistCountyCodes = ['09007', '10016', '09020'];

      final filteredCities = cities
          .where((city) => !blacklistCountyCodes.contains(city.countyId))
          .toList();

      for (final city in filteredCities) {
        expect(blacklistCountyCodes.contains(city.countyId), false);
      }
    });

    test('should find specific zip codes', () {
      final cities = DataService().loadData();

      final taipei110 = cities.where((city) => city.zipCode == 110).toList();
      expect(taipei110.isNotEmpty, true);

      final taoyuan333 = cities.where((city) => city.zipCode == 333).toList();
      expect(taoyuan333.isNotEmpty, true);
    });
  });
}
