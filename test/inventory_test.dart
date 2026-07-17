import 'package:flutter_test/flutter_test.dart';
import 'package:animal_care_stock/models/medicine.dart';
import 'package:animal_care_stock/models/batch.dart';
import 'package:animal_care_stock/models/settings.dart';
import 'package:animal_care_stock/models/app_data.dart';

void main() {
  group('Animal Care Stock Inventory Unit Tests', () {
    late Medicine sampleMed;
    late Batch batch1;
    late Batch batch2;

    setUp(() {
      sampleMed = Medicine(
        id: 'med_test_1',
        name: 'Test Medicine',
        category: 'Injections',
        company: 'Test Company',
        unit: 'Pcs',
        minStockLevel: 5,
        description: 'Test description',
      );

      // Batch 1 expires soon (10 days)
      batch1 = Batch(
        batchNumber: 'B-TEST01',
        medicineId: 'med_test_1',
        mfgDate: DateTime.now().subtract(const Duration(days: 30)),
        expiryDate: DateTime.now().add(const Duration(days: 10)),
        buyingPrice: 100.0,
        sellingPrice: 130.0,
        initialQuantity: 20,
        currentQuantity: 15,
      );

      // Batch 2 expires later (100 days)
      batch2 = Batch(
        batchNumber: 'B-TEST02',
        medicineId: 'med_test_1',
        mfgDate: DateTime.now().subtract(const Duration(days: 10)),
        expiryDate: DateTime.now().add(const Duration(days: 100)),
        buyingPrice: 110.0,
        sellingPrice: 145.0,
        initialQuantity: 30,
        currentQuantity: 25,
      );
    });

    test('Json Serialization / Deserialization of Medicine model', () {
      final json = sampleMed.toJson();
      expect(json['id'], 'med_test_1');
      expect(json['name'], 'Test Medicine');

      final deserialized = Medicine.fromJson(json);
      expect(deserialized.name, 'Test Medicine');
      expect(deserialized.minStockLevel, 5);
    });

    test('Json Serialization / Deserialization of Batch model', () {
      final json = batch1.toJson();
      expect(json['batchNumber'], 'B-TEST01');
      expect(json['currentQuantity'], 15);

      final deserialized = Batch.fromJson(json);
      expect(deserialized.batchNumber, 'B-TEST01');
      expect(deserialized.buyingPrice, 100.0);
    });

    test('Json Serialization / Deserialization of AppData model', () {
      final appData = AppData(
        medicines: [sampleMed],
        batches: [batch1, batch2],
        suppliers: [],
        transactions: [],
        categories: ['Injections'],
        settings: AppSettings(
          businessName: 'Test Biz',
          ownerName: 'Owner',
          phone: '',
          address: '',
          currencySymbol: '৳',
          defaultUnit: 'Pcs',
          expiryAlertDays: 30,
          passwordHash: 'dummy',
        ),
        createdDate: DateTime.now(),
        updatedDate: DateTime.now(),
        schemaVersion: 1,
      );

      final json = appData.toJson();
      expect(json['medicines'].length, 1);
      expect(json['batches'].length, 2);

      final deserialized = AppData.fromJson(json);
      expect(deserialized.medicines.first.name, 'Test Medicine');
      expect(deserialized.batches.length, 2);
    });
  });
}
