class Medicine {
  final String id;
  final String name;
  final String category;
  final String company;
  final String unit;
  final int minStockLevel;
  final String description;

  Medicine({
    required this.id,
    required this.name,
    required this.category,
    required this.company,
    required this.unit,
    required this.minStockLevel,
    this.description = '',
  });

  Medicine copyWith({
    String? id,
    String? name,
    String? category,
    String? company,
    String? unit,
    int? minStockLevel,
    String? description,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      company: company ?? this.company,
      unit: unit ?? this.unit,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      description: description ?? this.description,
    );
  }

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      company: json['company'],
      unit: json['unit'],
      minStockLevel: json['minStockLevel'] ?? 10,
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'company': company,
      'unit': unit,
      'minStockLevel': minStockLevel,
      'description': description,
    };
  }
}
