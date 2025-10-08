import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_city_picker/taiwan_city_picker.dart';

void main() {
  group('TaiwanCityPicker Widget Tests', () {
    testWidgets('TaiwanCityPicker should render with default settings', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TaiwanCityPicker())),
      );

      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle onChange callback', (
      WidgetTester tester,
    ) async {
      ChangeType? receivedChangeType;
      SelectedCounty? receivedCounty;
      SelectedDistrict? receivedDistrict;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(
              onChange: (changeType, county, district) {
                receivedChangeType = changeType;
                receivedCounty = county;
                receivedDistrict = district;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);

      expect(receivedChangeType, isNull);
      expect(receivedCounty, isNull);
      expect(receivedDistrict, isNull);
    });

    testWidgets('TaiwanCityPicker should render with vertical layout', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(layoutDirection: LayoutDirection.vertical),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should render with custom border', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.blue, width: 2),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should render with English language', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(language: Language.enUS, showZipCode: true),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle whitelist zip codes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(whitelistZipCode: [238, 333, 244]),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle blacklist county codes', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(
              blacklistCountyCode: ['09007', '10016', '09020'],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle default county code', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TaiwanCityPicker(defaultCountyCode: '63000')),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle default zip code', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TaiwanCityPicker(defaultZipCode: 110)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle location sorting', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(
              latitude: 24.0541621,
              longitude: 120.6478417,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);
    });

    testWidgets('TaiwanCityPicker should handle custom builders', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaiwanCityPicker(
              countyBuilder:
                  (
                    context,
                    counties,
                    selectedCounty,
                    onCountySelected,
                    hintText,
                  ) {
                    return Text('Custom County Builder');
                  },
              districtBuilder:
                  (
                    context,
                    districts,
                    selectedDistrict,
                    onDistrictSelected,
                    hintText,
                    enabled,
                  ) {
                    return Text('Custom District Builder');
                  },
              layoutBuilder: (context, countyWidget, districtWidget) {
                return Column(children: [countyWidget, districtWidget]);
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Custom County Builder'), findsOneWidget);
      expect(find.text('Custom District Builder'), findsOneWidget);
    });
  });

  group('TaiwanCityPickerController Tests', () {
    late TaiwanCityPickerController controller;

    setUp(() {
      controller = TaiwanCityPickerController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('Controller should initialize correctly', () {
      expect(controller.counties, isEmpty);
      expect(controller.districts, isEmpty);
      expect(controller.selectedCounty, isNull);
      expect(controller.selectedDistrict, isNull);
    });

    test('Controller should load counties', () {
      controller.loadCounty(stdWord: true);
      expect(controller.counties, isNotEmpty);
    });

    test('Controller should reset correctly', () {
      controller.loadCounty(stdWord: true);
      if (controller.counties.isNotEmpty) {
        controller.selectCounty(controller.counties.first, stdWord: true);
        expect(controller.selectedCounty, isNotNull);

        controller.reset();
        expect(controller.selectedCounty, isNull);
        expect(controller.selectedDistrict, isNull);
      }
    });

    test('Controller should set county by code', () {
      controller.loadCounty(stdWord: true);
      if (controller.counties.isNotEmpty) {
        final firstCountyCode = controller.counties.first.countyId;
        controller.setCountyCode(firstCountyCode, stdWord: true);
      }
    });

    test('Controller should set zip code', () {
      controller.loadCounty(stdWord: true);
      controller.setZipCode(110, stdWord: true);
    });

    testWidgets('Controller should work with widget', (
      WidgetTester tester,
    ) async {
      final controller = TaiwanCityPickerController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TaiwanCityPicker(controller: controller)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(TaiwanCityPicker), findsOneWidget);

      controller.dispose();
    });
  });

  group('Enum Tests', () {
    test('ChangeType enum should have correct values', () {
      expect(ChangeType.county, isA<ChangeType>());
      expect(ChangeType.district, isA<ChangeType>());
    });

    test('LayoutDirection enum should have correct values', () {
      expect(LayoutDirection.horizontal, isA<LayoutDirection>());
      expect(LayoutDirection.vertical, isA<LayoutDirection>());
    });

    test('Language enum should have correct values', () {
      expect(Language.zhTW, isA<Language>());
      expect(Language.enUS, isA<Language>());

      expect(Language.zhTW.isChinese, isTrue);
      expect(Language.enUS.isChinese, isFalse);
      expect(Language.enUS.isEnglish, isTrue);
      expect(Language.zhTW.isEnglish, isFalse);
    });
  });
}
