class StockTransaction {
  final String id;
  final String type; // 'IN' or 'OUT'
  final DateTime date;
  final String medicineId;
  final String medicineName;
  final String batchNumber;
  final int quantity;
  final double price; // Buying price for IN, Selling price for OUT
  final String partnerName; // Supplier for IN, Customer for OUT
  final String note;
  final double profit; // Only applicable for OUT

  StockTransaction({
    required this.id,
    required this.type,
    required this.date,
    required this.medicineId,
    required this.medicineName,
    required this.batchNumber,
    required this.quantity,
    required this.price,
    required this.partnerName,
    this.note = '',
    this.profit = 0.0,
  });

  StockTransaction copyWith({
    String? id,
    String? type,
    DateTime? date,
    String? medicineId,
    String? medicineName,
    String? batchNumber,
    int? quantity,
    double? price,
    String? partnerName,
    String? note,
    double? profit,
  }) {
    return StockTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      batchNumber: batchNumber ?? this.batchNumber,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      partnerName: partnerName ?? this.partnerName,
      note: note ?? this.note,
      profit: profit ?? this.profit,
    );
  }

  factory StockTransaction.fromJson(Map<String, dynamic> json) {
    return StockTransaction(
      id: json['id'],
      type: json['type'],
      date: DateTime.parse(json['date']),
      medicineId: json['medicineId'],
      medicineName: json['medicineName'] ?? '',
      batchNumber: json['batchNumber'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      partnerName: json['partnerName'] ?? '',
      note: json['note'] ?? '',
      profit: (json['profit'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'date': date.toIso8601String(),
      'medicineId': medicineId,
      'medicineName': medicineName,
      'batchNumber': batchNumber,
      'quantity': quantity,
      'price': price,
      'partnerName': partnerName,
      'note': note,
      'profit': profit,
    };
  }
}
