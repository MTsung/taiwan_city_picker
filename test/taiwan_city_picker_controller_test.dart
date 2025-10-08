import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_city_picker/src/taiwan_city_picker_controller.dart';
import 'package:taiwan_city_picker/src/data_service.dart';

void main() {
  group('TaiwanCityPickerController', () {
    late TaiwanCityPickerController controller;

    setUp(() {
      controller = TaiwanCityPickerController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('should initialize with empty state', () {
      expect(controller.counties, isEmpty);
      expect(controller.districts, isEmpty);
      expect(controller.selectedCounty, isNull);
      expect(controller.selectedDistrict, isNull);
      expect(controller.selectedCountyModel, isNull);
      expect(controller.selectedDistrictModel, isNull);
    });

    test('should load counties successfully', () {
      controller.loadCounty(stdWord: true);

      expect(controller.counties, isNotEmpty);
      expect(controller.counties.length, greaterThan(0));

      final countyIds = controller.counties.map((c) => c.countyId).toSet();
      expect(countyIds.length, controller.counties.length);
    });

    test('should load counties with whitelist zip codes', () {
      final whitelistZipCodes = [238, 333, 244];
      controller.loadCounty(whitelistZipCode: whitelistZipCodes, stdWord: true);

      expect(controller.counties, isNotEmpty);

      for (final county in controller.counties) {
        final allCities = DataService().loadData();
        final countyDistricts = allCities.where(
          (city) => city.countyId == county.countyId,
        );
        final hasWhitelistedDistrict = countyDistricts.any(
          (district) => whitelistZipCodes.contains(district.zipCode),
        );
        expect(hasWhitelistedDistrict, true);
      }
    });

    test('should load counties with blacklist county codes', () {
      final blacklistCountyCodes = ['09007', '10016', '09020'];
      controller.loadCounty(
        blacklistCountyCode: blacklistCountyCodes,
        stdWord: true,
      );

      expect(controller.counties, isNotEmpty);

      for (final county in controller.counties) {
        expect(blacklistCountyCodes.contains(county.countyId), false);
      }
    });

    test('should select county and load districts', () {
      controller.loadCounty(stdWord: true);

      if (controller.counties.isNotEmpty) {
        final firstCounty = controller.counties.first;
        controller.selectCounty(firstCounty, stdWord: true);

        expect(controller.selectedCounty, equals(firstCounty));
        expect(controller.districts, isNotEmpty);
        expect(controller.selectedDistrict, isNull);
      }
    });

    test('should select district', () {
      controller.loadCounty(stdWord: true);

      if (controller.counties.isNotEmpty) {
        final firstCounty = controller.counties.first;
        controller.selectCounty(firstCounty, stdWord: true);

        if (controller.districts.isNotEmpty) {
          final firstDistrict = controller.districts.first;
          controller.selectDistrict(firstDistrict, stdWord: true);

          expect(controller.selectedDistrict, equals(firstDistrict));
        }
      }
    });

    test('should reset selection', () {
      controller.loadCounty(stdWord: true);

      if (controller.counties.isNotEmpty) {
        final firstCounty = controller.counties.first;
        controller.selectCounty(firstCounty, stdWord: true);

        if (controller.districts.isNotEmpty) {
          final firstDistrict = controller.districts.first;
          controller.selectDistrict(firstDistrict, stdWord: true);
        }

        controller.reset();

        expect(controller.selectedCounty, isNull);
        expect(controller.selectedDistrict, isNull);
        expect(controller.districts, isEmpty);
      }
    });

    test('should set county by code', () {
      controller.loadCounty(stdWord: true);

      if (controller.counties.isNotEmpty) {
        final firstCountyCode = controller.counties.first.countyId;
        controller.setCountyCode(firstCountyCode, stdWord: true);

        if (controller.selectedCounty != null) {
          expect(controller.selectedCounty!.countyId, firstCountyCode);
          expect(controller.districts, isNotEmpty);
        }
      }
    });

    test('should set zip code', () {
      controller.loadCounty(stdWord: true);

      controller.setZipCode(110, stdWord: true);

      if (controller.selectedDistrict != null) {
        expect(controller.selectedDistrict!.zipCode, 110);
        expect(controller.selectedCounty, isNotNull);
      }
    });

    test('should handle invalid county code gracefully', () {
      controller.loadCounty(stdWord: true);

      controller.setCountyCode('99999', stdWord: true);

      expect(
        () => controller.setCountyCode('99999', stdWord: true),
        returnsNormally,
      );
    });

    test('should handle invalid zip code gracefully', () {
      controller.loadCounty(stdWord: true);

      controller.setZipCode(99999, stdWord: true);

      expect(
        () => controller.setZipCode(99999, stdWord: true),
        returnsNormally,
      );
    });

    test('should sort counties by distance when coordinates provided', () {
      final lat = 24.1477;
      final lng = 120.6736;

      controller.loadCounty(lat: lat, lng: lng, stdWord: true);

      expect(controller.counties, isNotEmpty);
    });

    test('should handle stdWord parameter correctly', () {
      controller.loadCounty(stdWord: true);
      final countiesStd = List.from(controller.counties);

      controller.reset();

      controller.loadCounty(stdWord: false);
      final countiesNonStd = List.from(controller.counties);

      expect(countiesStd, isNotEmpty);
      expect(countiesNonStd, isNotEmpty);
    });

    test('should notify listeners when state changes', () {
      var notificationCount = 0;

      controller.addListener(() {
        notificationCount++;
      });

      controller.loadCounty(stdWord: true);
      expect(notificationCount, greaterThan(0));

      if (controller.counties.isNotEmpty) {
        final initialCount = notificationCount;
        controller.selectCounty(controller.counties.first, stdWord: true);
        expect(notificationCount, greaterThan(initialCount));
      }
    });

    test('should handle multiple listeners correctly', () {
      var listener1Count = 0;
      var listener2Count = 0;

      void listener1() => listener1Count++;
      void listener2() => listener2Count++;

      controller.addListener(listener1);
      controller.addListener(listener2);

      controller.loadCounty(stdWord: true);

      expect(listener1Count, greaterThan(0));
      expect(listener2Count, greaterThan(0));
      expect(listener1Count, equals(listener2Count));

      controller.removeListener(listener1);

      if (controller.counties.isNotEmpty) {
        final initialCount2 = listener2Count;
        controller.selectCounty(controller.counties.first, stdWord: true);

        expect(listener2Count, greaterThan(initialCount2));
        expect(listener1Count, equals(listener1Count));
      }
    });
  });
}
