import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/payout_method.dart';
import '../models/withdrawal.dart';

class PayoutStorage {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _methodsRef =>
      _userRef.collection('payoutMethods');

  CollectionReference<Map<String, dynamic>> get _withdrawalsRef =>
      _userRef.collection('withdrawals');

  // الرصيد المتاح = المبيعات المكتملة - السحوبات غير الفاشلة
  Future<double> getBalance() async {
    const server = GetOptions(source: Source.server);

    final sales = await _userRef.collection('sales').get(server);
    final withdrawals = await _withdrawalsRef.get(server);

    double balance = 0;

    for (final doc in sales.docs) {
      final data = doc.data();
      final status = (data['status'] ?? '').toString().toLowerCase();

      if (status == 'completed') {
        balance += (data['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    for (final doc in withdrawals.docs) {
      final data = doc.data();
      final status = (data['status'] ?? '').toString().toLowerCase();

      if (!['rejected', 'failed', 'cancelled'].contains(status)) {
        balance -= (data['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return balance < 0 ? 0.0 : balance;
  }

  // جلب وسائل السحب
  Future<List<PayoutMethod>> getMethods() async {
    final snapshot = await _methodsRef
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PayoutMethod.fromMap(doc.id, doc.data()))
        .toList();
  }

  // حفظ وسيلة سحب
  Future<void> saveMethod(PayoutMethod method) async {
    final data = method.toMap();

    data['createdAt'] = FieldValue.serverTimestamp();

    await _methodsRef.doc(method.id).set(data);
  }

  // حذف وسيلة سحب
  Future<void> deleteMethod(String methodId) async {
    await _methodsRef.doc(methodId).delete();
  }

  // إنشاء طلب سحب جديد
  Future<String> createPendingWithdrawal({
    required double amount,
    required PayoutMethod method,
  }) async {
    if (amount <= 0) {
      throw Exception('Enter a valid withdrawal amount.');
    }

    final withdrawalRef = _withdrawalsRef.doc();
    final id = withdrawalRef.id;

    await _db.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(_userRef);

      if (!userSnapshot.exists) {
        throw Exception('Teacher profile was not found.');
      }

      final balance = await getBalance();

      // هامش صغير لأخطاء كسور double
      if (amount > balance + 0.001) {
        throw Exception('Insufficient balance.');
      }

      transaction.set(withdrawalRef, {
        'amount': amount,
        'provider': method.provider,
        'phoneNumber': method.phoneNumber,
        'methodId': method.id,
        'status': 'Pending',
        'message': 'Your withdrawal is being processed.',
        'transactionId': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // تعديل مستند المعلم يجبر أي طلب متزامن على إعادة حساب الرصيد
      transaction.update(_userRef, {
        'withdrawalCount': FieldValue.increment(1),
      });
    });

    return id;
  }

  // إكمال طلب السحب
  // المبلغ محجوز من وقت الطلب، ويرجع للرصيد تلقائياً لو فشل
  Future<void> completeWithdrawal({
    required String withdrawalId,
    required bool success,
    required String transactionId,
    required String message,
  }) async {
    final withdrawalRef = _withdrawalsRef.doc(withdrawalId);
    final currentBalance = await getBalance();

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(withdrawalRef);

      if (!snapshot.exists) {
        throw Exception('Withdrawal not found.');
      }

      final data = snapshot.data()!;

      if ((data['status']?.toString() ?? 'Pending') != 'Pending') {
        throw Exception(
          'This withdrawal has already been processed.',
        );
      }

      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;

      transaction.update(withdrawalRef, {
        'status': success ? 'Success' : 'Failed',
        'transactionId': transactionId,
        'message': message,
        'balanceAfter': success
            ? currentBalance
            : currentBalance + amount,
        'processedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // جلب سجل عمليات السحب
  Future<List<Withdrawal>> getWithdrawals() async {
    final snapshot = await _withdrawalsRef
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Withdrawal.fromMap(doc.id, doc.data()))
        .toList();
  }
}
