
import 'package:cloud_firestore/cloud_firestore.dart';

class Withdrawal {
  final String id;
  final double amount;
  final String provider;
  final String phoneNumber;
  final String status;
  final DateTime? createdAt;
  final String transactionId;
  final String message;
  final double? balanceAfter;

  const Withdrawal({
    required this.id,
    required this.amount,
    required this.provider,
    required this.phoneNumber,
    required this.status,
    this.createdAt,
    this.transactionId = '',
    this.message = '',
    this.balanceAfter,
  });

  factory Withdrawal.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    final date = map['createdAt'];

    return Withdrawal(
      id: id,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      provider: map['provider']?.toString() ?? '',
      phoneNumber: map['phoneNumber']?.toString() ?? '',
      status: map['status']?.toString() ?? 'Pending',
      createdAt: date is Timestamp ? date.toDate() : null,
      transactionId: map['transactionId']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      balanceAfter: (map['balanceAfter'] as num?)?.toDouble(),
    );
  }
}
