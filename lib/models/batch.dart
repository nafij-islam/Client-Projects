class Batch {
  final String batchNumber;
  final String medicineId;
  final DateTime mfgDate;
  final DateTime expiryDate;
  final double buyingPrice;
  final double sellingPrice;
  final int initialQuantity;
  final int currentQuantity;

  Batch({
    required this.batchNumber,
    required this.medicineId,
    required this.mfgDate,
    required this.expiryDate,
    required this.buyingPrice,
    required this.sellingPrice,
    required this.initialQuantity,
    required this.currentQuantity,
  });

  Batch copyWith({
    String? batchNumber,
    String? medicineId,
    DateTime? mfgDate,
    DateTime? expiryDate,
    double? buyingPrice,
    double? sellingPrice,
    int? initialQuantity,
    int? currentQuantity,
  }) {
    return Batch(
      batchNumber: batchNumber ?? this.batchNumber,
      medicineId: medicineId ?? this.medicineId,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      buyingPrice: buyingPrice ?? this.buyingPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      initialQuantity: initialQuantity ?? this.initialQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
    );
  }

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      batchNumber: json['batchNumber'],
      medicineId: json['medicineId'],
      mfgDate: DateTime.parse(json['mfgDate']),
      expiryDate: DateTime.parse(json['expiryDate']),
      buyingPrice: (json['buyingPrice'] as num).toDouble(),
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      initialQuantity: json['initialQuantity'],
      currentQuantity: json['currentQuantity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batchNumber': batchNumber,
      'medicineId': medicineId,
      'mfgDate': mfgDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'buyingPrice': buyingPrice,
      'sellingPrice': sellingPrice,
      'initialQuantity': initialQuantity,
      'currentQuantity': currentQuantity,
    };
  }
}
