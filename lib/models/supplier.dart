class Supplier {
  final String id;
  final String name;
  final String companyName;
  final String phone;
  final String email;
  final String address;
  final String notes;

  Supplier({
    required this.id,
    required this.name,
    required this.companyName,
    required this.phone,
    this.email = '',
    required this.address,
    this.notes = '',
  });

  Supplier copyWith({
    String? id,
    String? name,
    String? companyName,
    String? phone,
    String? email,
    String? address,
    String? notes,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      companyName: companyName ?? this.companyName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
    );
  }

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'],
      companyName: json['companyName'],
      phone: json['phone'],
      email: json['email'] ?? '',
      address: json['address'],
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'companyName': companyName,
      'phone': phone,
      'email': email,
      'address': address,
      'notes': notes,
    };
  }
}
