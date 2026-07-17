import 'medicine.dart';
import 'batch.dart';
import 'supplier.dart';
import 'transaction.dart';
import 'settings.dart';

class AppData {
  final List<Medicine> medicines;
  final List<Batch> batches;
  final List<Supplier> suppliers;
  final List<StockTransaction> transactions;
  final List<String> categories;
  final AppSettings settings;
  final DateTime createdDate;
  final DateTime updatedDate;
  final int schemaVersion;

  AppData({
    required this.medicines,
    required this.batches,
    required this.suppliers,
    required this.transactions,
    required this.categories,
    required this.settings,
    required this.createdDate,
    required this.updatedDate,
    required this.schemaVersion,
  });

  AppData copyWith({
    List<Medicine>? medicines,
    List<Batch>? batches,
    List<Supplier>? suppliers,
    List<StockTransaction>? transactions,
    List<String>? categories,
    AppSettings? settings,
    DateTime? createdDate,
    DateTime? updatedDate,
    int? schemaVersion,
  }) {
    return AppData(
      medicines: medicines ?? this.medicines,
      batches: batches ?? this.batches,
      suppliers: suppliers ?? this.suppliers,
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      settings: settings ?? this.settings,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  factory AppData.fromJson(Map<String, dynamic> json) {
    return AppData(
      medicines: (json['medicines'] as List?)
              ?.map((e) => Medicine.fromJson(e))
              .toList() ??
          [],
      batches:
          (json['batches'] as List?)?.map((e) => Batch.fromJson(e)).toList() ??
              [],
      suppliers: (json['suppliers'] as List?)
              ?.map((e) => Supplier.fromJson(e))
              .toList() ??
          [],
      transactions: (json['transactions'] as List?)
              ?.map((e) => StockTransaction.fromJson(e))
              .toList() ??
          [],
      categories:
          (json['categories'] as List?)?.map((e) => e.toString()).toList() ??
              ['Injections', 'Bolus', 'Syrups', 'Powder', 'Supplements'],
      settings: json['settings'] != null
          ? AppSettings.fromJson(json['settings'])
          : AppSettings(
              businessName: 'Animal Care Stock',
              ownerName: 'Admin',
              phone: '',
              address: '',
              currencySymbol: '৳',
              defaultUnit: 'Pcs',
              expiryAlertDays: 30,
              passwordHash:
                  '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', // admin123
            ),
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'])
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : DateTime.now(),
      schemaVersion: json['schemaVersion'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicines': medicines.map((e) => e.toJson()).toList(),
      'batches': batches.map((e) => e.toJson()).toList(),
      'suppliers': suppliers.map((e) => e.toJson()).toList(),
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'categories': categories,
      'settings': settings.toJson(),
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
      'schemaVersion': schemaVersion,
    };
  }

  factory AppData.empty() {
    return AppData(
      medicines: [],
      batches: [],
      suppliers: [],
      transactions: [],
      categories: ['Injections', 'Bolus', 'Syrups', 'Powder', 'Supplements'],
      settings: AppSettings(
        businessName: 'Animal Care Stock',
        ownerName: 'Admin',
        phone: '',
        address: '',
        currencySymbol: '৳',
        defaultUnit: 'Pcs',
        expiryAlertDays: 30,
        passwordHash:
            '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', // admin123
      ),
      createdDate: DateTime.now(),
      updatedDate: DateTime.now(),
      schemaVersion: 1,
    );
  }
}
