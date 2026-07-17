class AppSettings {
  final String businessName;
  final String ownerName;
  final String phone;
  final String address;
  final String currencySymbol;
  final String defaultUnit;
  final int expiryAlertDays;
  final String passwordHash;

  AppSettings({
    required this.businessName,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.currencySymbol,
    required this.defaultUnit,
    required this.expiryAlertDays,
    required this.passwordHash,
  });

  AppSettings copyWith({
    String? businessName,
    String? ownerName,
    String? phone,
    String? address,
    String? currencySymbol,
    String? defaultUnit,
    int? expiryAlertDays,
    String? passwordHash,
  }) {
    return AppSettings(
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      expiryAlertDays: expiryAlertDays ?? this.expiryAlertDays,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      businessName: json['businessName'] ?? 'Animal Care Stock',
      ownerName: json['ownerName'] ?? 'Admin',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      currencySymbol: json['currencySymbol'] ?? '৳',
      defaultUnit: json['defaultUnit'] ?? 'Pcs',
      expiryAlertDays: json['expiryAlertDays'] ?? 30,
      passwordHash: json['passwordHash'] ??
          '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', // Default SHA-256 for admin123
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'currencySymbol': currencySymbol,
      'defaultUnit': defaultUnit,
      'expiryAlertDays': expiryAlertDays,
      'passwordHash': passwordHash,
    };
  }
}
