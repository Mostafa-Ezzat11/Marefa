
import 'package:flutter/material.dart';

import '../models/withdrawal.dart';
import 'withdrawal_result_page.dart';

class WithdrawalSuccessPage extends StatelessWidget {
  final Withdrawal withdrawal;

  const WithdrawalSuccessPage({
    super.key,
    required this.withdrawal,
  });

  @override
  Widget build(BuildContext context) {
    return WithdrawalResultPage(
      success: withdrawal.status.toLowerCase() == 'success',
      amount: withdrawal.amount,
      transactionId: withdrawal.transactionId,
      message: withdrawal.message.isEmpty
          ? 'Your withdrawal request has been processed.'
          : withdrawal.message,
    );
  }
}
