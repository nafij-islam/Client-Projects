import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/app_data.dart';
import '../models/medicine.dart';
import '../models/batch.dart';
import '../models/supplier.dart';
import '../models/transaction.dart';
import '../models/settings.dart';
import '../core/services/storage_service.dart';

class DataRepository extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  AppData _data = AppData.empty();
  bool _isLoading = false;

  AppData get data => _data;
  bool get isLoading => _isLoading;

  // Load data from file
  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _data = await _storageService.loadData();

    // Populate sample data if empty
    if (_data.medicines.isEmpty) {
      await _populateSampleData();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> save() async {
    _data = _data.copyWith(updatedDate: DateTime.now());
    await _storageService.saveData(_data);
    notifyListeners();
  }

  // Populate sample data
  Future<void> _populateSampleData() async {
    final now = DateTime.now();
    final sampleMedicines = [
      Medicine(
          id: 'med_1',
          name: 'Oxytet',
          category: 'Injections',
          company: 'Renata',
          unit: 'Pcs',
          minStockLevel: 10,
          description: 'Broad spectrum antibiotic injection.'),
      Medicine(
          id: 'med_2',
          name: 'Vitamin AD3E',
          category: 'Injections',
          company: 'Acme',
          unit: 'Pcs',
          minStockLevel: 15,
          description: 'Vitamin supplement injection.'),
      Medicine(
          id: 'med_3',
          name: 'Calcium Bolus',
          category: 'Bolus',
          company: 'Square',
          unit: 'Pcs',
          minStockLevel: 20,
          description: 'Calcium supplement bolus.'),
      Medicine(
          id: 'med_4',
          name: 'Albendazole Bolus',
          category: 'Bolus',
          company: 'Incepta',
          unit: 'Pcs',
          minStockLevel: 10,
          description: 'De-worming bolus.'),
      Medicine(
          id: 'med_5',
          name: 'Ivermectin Injection',
          category: 'Injections',
          company: 'Renata',
          unit: 'Pcs',
          minStockLevel: 5,
          description: 'Anti-parasitic injection.'),
      Medicine(
          id: 'med_6',
          name: 'Enrofloxacin 10%',
          category: 'Syrups',
          company: 'Acme',
          unit: 'Pcs',
          minStockLevel: 8,
          description: 'Antibiotic oral solution.'),
      Medicine(
          id: 'med_7',
          name: 'Multivitamin Syrup',
          category: 'Syrups',
          company: 'Square',
          unit: 'Pcs',
          minStockLevel: 12,
          description: 'General tonic syrup.'),
      Medicine(
          id: 'med_8',
          name: 'Livertonic',
          category: 'Syrups',
          company: 'Renata',
          unit: 'Pcs',
          minStockLevel: 15,
          description: 'Liver support syrup.'),
    ];

    final sampleBatches = [
      Batch(
          batchNumber: 'B-OXY01',
          medicineId: 'med_1',
          mfgDate: now.subtract(const Duration(days: 60)),
          expiryDate: now.add(const Duration(days: 10)),
          buyingPrice: 120.0,
          sellingPrice: 150.0,
          initialQuantity: 30,
          currentQuantity: 25),
      Batch(
          batchNumber: 'B-VIT02',
          medicineId: 'med_2',
          mfgDate: now.subtract(const Duration(days: 90)),
          expiryDate: now.add(const Duration(days: 120)),
          buyingPrice: 80.0,
          sellingPrice: 100.0,
          initialQuantity: 50,
          currentQuantity: 40),
      Batch(
          batchNumber: 'B-CAL03',
          medicineId: 'med_3',
          mfgDate: now.subtract(const Duration(days: 30)),
          expiryDate: now.add(const Duration(days: 180)),
          buyingPrice: 40.0,
          sellingPrice: 50.0,
          initialQuantity: 30,
          currentQuantity: 30),
      Batch(
          batchNumber: 'B-ALB04',
          medicineId: 'med_4',
          mfgDate: now.subtract(const Duration(days: 120)),
          expiryDate: now.add(const Duration(days: 200)),
          buyingPrice: 15.0,
          sellingPrice: 20.0,
          initialQuantity: 20,
          currentQuantity: 20),
      Batch(
          batchNumber: 'B-IVE05',
          medicineId: 'med_5',
          mfgDate: now.subtract(const Duration(days: 150)),
          expiryDate: now.add(const Duration(days: 5)),
          buyingPrice: 200.0,
          sellingPrice: 250.0,
          initialQuantity: 15,
          currentQuantity: 15),
      Batch(
          batchNumber: 'B-ENR06',
          medicineId: 'med_6',
          mfgDate: now.subtract(const Duration(days: 45)),
          expiryDate: now.add(const Duration(days: 25)),
          buyingPrice: 90.0,
          sellingPrice: 120.0,
          initialQuantity: 35,
          currentQuantity: 35),
      Batch(
          batchNumber: 'B-MUL07',
          medicineId: 'med_7',
          mfgDate: now.subtract(const Duration(days: 300)),
          expiryDate: now.subtract(const Duration(days: 10)),
          buyingPrice: 110.0,
          sellingPrice: 140.0,
          initialQuantity: 50,
          currentQuantity: 50), // Expired
      Batch(
          batchNumber: 'B-LIV08',
          medicineId: 'med_8',
          mfgDate: now.subtract(const Duration(days: 75)),
          expiryDate: now.add(const Duration(days: 15)),
          buyingPrice: 150.0,
          sellingPrice: 180.0,
          initialQuantity: 28,
          currentQuantity: 28),
    ];

    final sampleSuppliers = [
      Supplier(
          id: 'sup_1',
          name: 'Rahman Enterprise',
          companyName: 'Renata Agent',
          phone: '01711122233',
          address: 'Dhaka, Bangladesh',
          notes: 'Main supplier for Renata products.'),
      Supplier(
          id: 'sup_2',
          name: 'Kalam & Sons',
          companyName: 'Acme Agent',
          phone: '01811223344',
          address: 'Chittagong, Bangladesh'),
      Supplier(
          id: 'sup_3',
          name: 'Square Vet Dist',
          companyName: 'Square Agent',
          phone: '01911334455',
          address: 'Sylhet, Bangladesh'),
    ];

    final sampleTransactions = <StockTransaction>[];
    for (var b in sampleBatches) {
      final med =
          sampleMedicines.firstWhere((element) => element.id == b.medicineId);
      sampleTransactions.add(
        StockTransaction(
          id: 'tx_${b.batchNumber}',
          type: 'IN',
          date: b.mfgDate,
          medicineId: b.medicineId,
          medicineName: med.name,
          batchNumber: b.batchNumber,
          quantity: b.initialQuantity,
          price: b.buyingPrice,
          partnerName: 'Opening Stock',
          note: 'Initial stock load.',
        ),
      );
    }

    _data = _data.copyWith(
      medicines: sampleMedicines,
      batches: sampleBatches,
      suppliers: sampleSuppliers,
      transactions: sampleTransactions,
      createdDate: now,
      updatedDate: now,
    );
    await _storageService.saveData(_data);
  }

  // ----------------------------------------------------
  // MEDICINES METHODS
  // ----------------------------------------------------

  bool addMedicine(Medicine med,
      {String? batchNumber,
      DateTime? mfgDate,
      DateTime? expiryDate,
      double? buyingPrice,
      double? sellingPrice,
      int? openingQuantity}) {
    final isDuplicate = _data.medicines.any((m) =>
        m.name.toLowerCase() == med.name.toLowerCase() &&
        m.company.toLowerCase() == med.company.toLowerCase());
    if (isDuplicate) return false;

    final updatedMedicines = List<Medicine>.from(_data.medicines)..add(med);
    final updatedBatches = List<Batch>.from(_data.batches);
    final updatedTransactions = List<StockTransaction>.from(_data.transactions);

    if (openingQuantity != null &&
        openingQuantity > 0 &&
        batchNumber != null &&
        batchNumber.isNotEmpty) {
      final batchExists = _data.batches.any((b) =>
          b.batchNumber.toLowerCase() == batchNumber.toLowerCase() &&
          b.medicineId == med.id);
      if (batchExists) return false;

      final newBatch = Batch(
        batchNumber: batchNumber,
        medicineId: med.id,
        mfgDate: mfgDate ?? DateTime.now(),
        expiryDate: expiryDate ?? DateTime.now().add(const Duration(days: 365)),
        buyingPrice: buyingPrice ?? 0.0,
        sellingPrice: sellingPrice ?? 0.0,
        initialQuantity: openingQuantity,
        currentQuantity: openingQuantity,
      );
      updatedBatches.add(newBatch);

      updatedTransactions.add(
        StockTransaction(
          id: 'tx_opening_${DateTime.now().millisecondsSinceEpoch}',
          type: 'IN',
          date: mfgDate ?? DateTime.now(),
          medicineId: med.id,
          medicineName: med.name,
          batchNumber: batchNumber,
          quantity: openingQuantity,
          price: buyingPrice ?? 0.0,
          partnerName: 'Opening Stock',
          note: 'Opening stock entry.',
        ),
      );
    }

    _data = _data.copyWith(
      medicines: updatedMedicines,
      batches: updatedBatches,
      transactions: updatedTransactions,
    );
    save();
    return true;
  }

  void editMedicine(Medicine med) {
    final index = _data.medicines.indexWhere((m) => m.id == med.id);
    if (index != -1) {
      final updated = List<Medicine>.from(_data.medicines)..[index] = med;
      _data = _data.copyWith(medicines: updated);
      save();
    }
  }

  void deleteMedicine(String id) {
    final updatedMedicines = List<Medicine>.from(_data.medicines)
      ..removeWhere((m) => m.id == id);
    final updatedBatches = List<Batch>.from(_data.batches)
      ..removeWhere((b) => b.medicineId == id);
    final updatedTransactions = List<StockTransaction>.from(_data.transactions)
      ..removeWhere((t) => t.medicineId == id);

    _data = _data.copyWith(
      medicines: updatedMedicines,
      batches: updatedBatches,
      transactions: updatedTransactions,
    );
    save();
  }

  // ----------------------------------------------------
  // STOCK IN METHODS
  // ----------------------------------------------------

  void stockIn({
    required String supplier,
    required DateTime date,
    required String medicineId,
    required String batchNumber,
    required DateTime mfgDate,
    required DateTime expiryDate,
    required int quantity,
    required double buyingPrice,
    required double sellingPrice,
    String note = '',
  }) {
    final updatedBatches = List<Batch>.from(_data.batches);
    final batchIndex = updatedBatches.indexWhere((b) =>
        b.batchNumber.toLowerCase() == batchNumber.toLowerCase() &&
        b.medicineId == medicineId);

    if (batchIndex != -1) {
      final existingBatch = updatedBatches[batchIndex];
      updatedBatches[batchIndex] = existingBatch.copyWith(
        currentQuantity: existingBatch.currentQuantity + quantity,
        initialQuantity: existingBatch.initialQuantity + quantity,
        buyingPrice: buyingPrice,
        sellingPrice: sellingPrice,
        expiryDate: expiryDate,
        mfgDate: mfgDate,
      );
    } else {
      updatedBatches.add(
        Batch(
          batchNumber: batchNumber,
          medicineId: medicineId,
          mfgDate: mfgDate,
          expiryDate: expiryDate,
          buyingPrice: buyingPrice,
          sellingPrice: sellingPrice,
          initialQuantity: quantity,
          currentQuantity: quantity,
        ),
      );
    }

    final med = _data.medicines.firstWhere((m) => m.id == medicineId);
    final updatedTransactions = List<StockTransaction>.from(_data.transactions)
      ..add(
        StockTransaction(
          id: 'tx_in_${DateTime.now().millisecondsSinceEpoch}',
          type: 'IN',
          date: date,
          medicineId: medicineId,
          medicineName: med.name,
          batchNumber: batchNumber,
          quantity: quantity,
          price: buyingPrice,
          partnerName: supplier,
          note: note,
        ),
      );

    _data = _data.copyWith(
      batches: updatedBatches,
      transactions: updatedTransactions,
    );
    save();
  }

  // ----------------------------------------------------
  // STOCK OUT METHODS
  // ----------------------------------------------------

  int getAvailableStock(String medicineId) {
    return _data.batches
        .where((b) => b.medicineId == medicineId)
        .fold(0, (sum, b) => sum + b.currentQuantity);
  }

  int getBatchAvailableStock(String medicineId, String batchNumber) {
    return _data.batches
        .where(
            (b) => b.medicineId == medicineId && b.batchNumber == batchNumber)
        .fold(0, (sum, b) => sum + b.currentQuantity);
  }

  bool stockOut({
    required String customer,
    required DateTime date,
    required String medicineId,
    required String batchNumber,
    required int quantity,
    required double sellingPrice,
    String note = '',
  }) {
    final available = getAvailableStock(medicineId);
    if (quantity > available) return false;

    final updatedBatches = List<Batch>.from(_data.batches);
    final updatedTransactions = List<StockTransaction>.from(_data.transactions);
    final med = _data.medicines.firstWhere((m) => m.id == medicineId);

    int remainingQtyToDeduct = quantity;

    if (batchNumber.isNotEmpty) {
      final batchIndex = updatedBatches.indexWhere(
          (b) => b.batchNumber == batchNumber && b.medicineId == medicineId);
      if (batchIndex == -1) return false;

      final b = updatedBatches[batchIndex];
      if (b.currentQuantity < quantity) return false;

      updatedBatches[batchIndex] = b.copyWith(
        currentQuantity: b.currentQuantity - quantity,
      );

      final profit = (sellingPrice - b.buyingPrice) * quantity;
      updatedTransactions.add(
        StockTransaction(
          id: 'tx_out_${DateTime.now().millisecondsSinceEpoch}',
          type: 'OUT',
          date: date,
          medicineId: medicineId,
          medicineName: med.name,
          batchNumber: batchNumber,
          quantity: quantity,
          price: sellingPrice,
          partnerName: customer.isEmpty ? 'Walk-in Customer' : customer,
          note: note,
          profit: profit,
        ),
      );
    } else {
      final activeBatches = updatedBatches
          .where((b) => b.medicineId == medicineId && b.currentQuantity > 0)
          .toList()
        ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

      if (activeBatches.isEmpty) return false;

      for (var ab in activeBatches) {
        if (remainingQtyToDeduct <= 0) break;

        final batchIndex = updatedBatches.indexWhere((b) =>
            b.batchNumber == ab.batchNumber && b.medicineId == medicineId);
        if (batchIndex == -1) continue;

        final currentBatch = updatedBatches[batchIndex];
        final deductQty = currentBatch.currentQuantity >= remainingQtyToDeduct
            ? remainingQtyToDeduct
            : currentBatch.currentQuantity;

        updatedBatches[batchIndex] = currentBatch.copyWith(
          currentQuantity: currentBatch.currentQuantity - deductQty,
        );

        remainingQtyToDeduct -= deductQty;
        final profit = (sellingPrice - currentBatch.buyingPrice) * deductQty;

        updatedTransactions.add(
          StockTransaction(
            id: 'tx_out_${DateTime.now().millisecondsSinceEpoch}_${currentBatch.batchNumber}',
            type: 'OUT',
            date: date,
            medicineId: medicineId,
            medicineName: med.name,
            batchNumber: currentBatch.batchNumber,
            quantity: deductQty,
            price: sellingPrice,
            partnerName: customer.isEmpty ? 'Walk-in Customer' : customer,
            note: note,
            profit: profit,
          ),
        );
      }
    }

    _data = _data.copyWith(
      batches: updatedBatches,
      transactions: updatedTransactions,
    );
    save();
    return true;
  }

  // ----------------------------------------------------
  // SUPPLIER METHODS
  // ----------------------------------------------------

  void addSupplier(Supplier sup) {
    final updated = List<Supplier>.from(_data.suppliers)..add(sup);
    _data = _data.copyWith(suppliers: updated);
    save();
  }

  void editSupplier(Supplier sup) {
    final index = _data.suppliers.indexWhere((s) => s.id == sup.id);
    if (index != -1) {
      final updated = List<Supplier>.from(_data.suppliers)..[index] = sup;
      _data = _data.copyWith(suppliers: updated);
      save();
    }
  }

  void deleteSupplier(String id) {
    final updated = List<Supplier>.from(_data.suppliers)
      ..removeWhere((s) => s.id == id);
    _data = _data.copyWith(suppliers: updated);
    save();
  }

  // ----------------------------------------------------
  // CATEGORIES METHODS
  // ----------------------------------------------------

  void addCategory(String category) {
    if (!_data.categories.contains(category)) {
      final updated = List<String>.from(_data.categories)..add(category);
      _data = _data.copyWith(categories: updated);
      save();
    }
  }

  void deleteCategory(String category) {
    final updated = List<String>.from(_data.categories)..remove(category);
    _data = _data.copyWith(categories: updated);
    save();
  }

  // ----------------------------------------------------
  // SETTINGS METHODS
  // ----------------------------------------------------

  void updateSettings(AppSettings settings) {
    _data = _data.copyWith(settings: settings);
    save();
  }

  // ----------------------------------------------------
  // BACKUP & RESTORE METHODS
  // ----------------------------------------------------

  Future<String> exportBackupData() async {
    return await _storageService.exportBackupPath();
  }

  Future<bool> importBackupData(String jsonContent) async {
    try {
      final decoded = jsonDecode(jsonContent) as Map<String, dynamic>;
      if (!decoded.containsKey('schemaVersion') ||
          !decoded.containsKey('settings')) {
        return false;
      }

      await _storageService.saveData(_data);

      final importedData = AppData.fromJson(decoded);
      _data = importedData;
      await save();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> restoreAutomaticBackup() async {
    final hasBackup = await _storageService.backupExists();
    if (hasBackup) {
      final success = await _storageService.restoreBackup();
      if (success) {
        await load(); // Reload memory
        return true;
      }
    }
    return false;
  }

  Future<void> resetAllData() async {
    await _storageService.saveData(_data);
    await _storageService.clearAllData();
    _data = AppData.empty();
    await _populateSampleData();
    notifyListeners();
  }
}
