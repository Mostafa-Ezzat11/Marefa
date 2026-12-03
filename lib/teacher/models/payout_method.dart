
class PayoutMethod {
  final String id;
  final String provider;
  final String holderName;
  final String phoneNumber;
  final bool isDefault;
  final DateTime? createdAt;

  const PayoutMethod({
    required this.id,
    required this.provider,
    required this.holderName,
    required this.phoneNumber,
    this.isDefault = false,
    this.createdAt,
  });

  // نحافظ على توافق الصفحات القديمة التي تستخدم method.type
  String get type => provider;

  String get lastFourDigits {
    if (phoneNumber.length < 4) return phoneNumber;
    return phoneNumber.substring(phoneNumber.length - 4);
  }

  String get displayDetails {
    if (phoneNumber.length < 4) return phoneNumber;
    final prefix = phoneNumber.substring(0, phoneNumber.length - 4);
    return '$prefix••••';
  }

  Map<String, dynamic> toMap() {
    return {
      'type': 'wallet',
      'provider': provider,
      'holderName': holderName,
      'phoneNumber': phoneNumber,
      'lastFourDigits': lastFourDigits,
      'isDefault': isDefault,
    };
  }

  factory PayoutMethod.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    final rawType = map['type']?.toString() ?? '';
    final provider =
        map['provider']?.toString() ??
            (rawType == 'wallet' ? 'Vodafone Cash' : rawType);

    final phone = map['phoneNumber']?.toString() ?? '';

    return PayoutMethod(
      id: id,
      provider: provider,
      holderName: map['holderName']?.toString() ?? '',
      phoneNumber: phone,
      isDefault: map['isDefault'] == true,
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : null,
    );
  }
}
