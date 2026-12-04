import 'package:flutter/material.dart';

import '../../constants.dart';
import '../services/fake_payment_gateway.dart';
import '../services/payout_storage.dart';
import 'withdrawal_result_page.dart';

class PaymentProcessingPage extends StatefulWidget {
  final String withdrawalId;
  final double amount;
  final FakePaymentScenario scenario;

  const PaymentProcessingPage({
    super.key,
    required this.withdrawalId,
    required this.amount,
    required this.scenario,
  });

  @override
  State<PaymentProcessingPage> createState() =>
      _PaymentProcessingPageState();
}

class _PaymentProcessingPageState
    extends State<PaymentProcessingPage> {
  bool _started = false;
  String _statusText =
      'Please wait while we process your withdrawal.';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_started) {
        _started = true;
        _processPayment();
      }
    });
  }

  Future<void> _processPayment() async {
    try {
      final gateway = FakePaymentGateway();

      final result = await gateway.processPayment(
        scenario: widget.scenario,
      );

      if (!mounted) return;

      setState(() {
        _statusText = 'Saving transaction details...';
      });

      await PayoutStorage().completeWithdrawal(
        withdrawalId: widget.withdrawalId,
        success: result.success,
        transactionId: result.transactionId,
        message: result.message,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => WithdrawalResultPage(
            success: result.success,
            amount: widget.amount,
            transactionId: result.transactionId,
            message: result.message,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _statusText = 'Could not complete the transaction.';
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Processing error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'Processing Payment',
            style: TextStyle(
              color: AppColors.largeTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 125,
                  height: 125,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(
                      alpha: 0.10,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                      strokeWidth: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Processing Your Withdrawal',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.largeTextColor,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _statusText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.subTextColor,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Withdrawal Amount',
                        style: TextStyle(
                          color: AppColors.subTextColor,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'EGP ${widget.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primaryDarkColor,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Please do not close the app during processing.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.orangeColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
