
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

  // إضافة الرصيد التجريبي مرة واحدة فقط
  Future<void> initializeDemoBalance() async {
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(_userRef);

      if (!snapshot.exists) {
        throw Exception('Teacher profile was not found.');
      }

      final data = snapshot.data() ?? {};

      if (data['availableBalance'] == null) {
        transaction.update(_userRef, {
          'availableBalance': 360.0,
        });
      }
    });
  }

  // جلب الرصيد
  Future<double> getBalance() async {
    await initializeDemoBalance();

    final snapshot = await _userRef.get();
    final data = snapshot.data() ?? {};

    return (data['availableBalance'] as num?)?.toDouble() ?? 0.0;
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

      final data = userSnapshot.data() ?? {};

      final balance =
          (data['availableBalance'] as num?)?.toDouble() ?? 0.0;

      if (amount > balance) {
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
    });

    return id;
  }

  // إكمال طلب السحب وتحديث الرصيد
  // يتم خصم الرصيد عند النجاح فقط
  Future<void> completeWithdrawal({
    required String withdrawalId,
    required bool success,
    required String transactionId,
    required String message,
  }) async {
    final withdrawalRef = _withdrawalsRef.doc(withdrawalId);

    await _db.runTransaction((transaction) async {
      // قراءة بيانات الطلب
      final withdrawalSnapshot =
      await transaction.get(withdrawalRef);

      // قراءة بيانات المعلم
      final userSnapshot = await transaction.get(_userRef);

      if (!withdrawalSnapshot.exists || !userSnapshot.exists) {
        throw Exception('Withdrawal or teacher profile not found.');
      }

      final withdrawalData = withdrawalSnapshot.data()!;

      final currentStatus =
          withdrawalData['status']?.toString() ?? 'Pending';

      if (currentStatus != 'Pending') {
        throw Exception(
          'This withdrawal has already been processed.',
        );
      }

      final amount =
          (withdrawalData['amount'] as num?)?.toDouble() ?? 0.0;

      final userData = userSnapshot.data() ?? {};

      final balance =
          (userData['availableBalance'] as num?)?.toDouble() ?? 0.0;

      if (success) {
        if (amount <= 0 || amount > balance) {
          throw Exception('Insufficient balance.');
        }

        final newBalance = balance - amount;

        transaction.update(_userRef, {
          'availableBalance': newBalance,
        });

        transaction.update(withdrawalRef, {
          'status': 'Success',
          'transactionId': transactionId,
          'message': message,
          'balanceAfter': newBalance,
          'processedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // الفشل لا يخصم أي مبلغ
        transaction.update(withdrawalRef, {
          'status': 'Failed',
          'transactionId': transactionId,
          'message': message,
          'balanceAfter': balance,
          'processedAt': FieldValue.serverTimestamp(),
        });
      }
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
