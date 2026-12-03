
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants.dart';
import '../models/payout_method.dart';
import '../services/payout_storage.dart';
import '../services/fake_payment_gateway.dart';
import '../widgets/primary_button.dart';
import 'payment_processing_page.dart';

class WithdrawalConfirmationPage extends StatefulWidget {
  final double amount;
  final PayoutMethod method;

  const WithdrawalConfirmationPage({
    super.key,
    required this.amount,
    required this.method,
  });

  @override
  State<WithdrawalConfirmationPage> createState() =>
      _WithdrawalConfirmationPageState();
}

class _WithdrawalConfirmationPageState
    extends State<WithdrawalConfirmationPage> {

  // إنشاء نسخة من خدمة التخزين
  final PayoutStorage _payoutStorage = PayoutStorage();

  bool _submitting = false;

  Future<void> _confirm() async {
    if (_submitting) return;

    setState(() {
      _submitting = true;
    });

    try {
      // إنشاء طلب السحب في Firebase
      final withdrawalId =
      await _payoutStorage.createPendingWithdrawal(
        amount: widget.amount,
        method: widget.method,
      );

      // تحديد نتيجة المحاكاة تلقائيًا
      // 90% نجاح و10% فشل
      final random = math.Random();

      final scenario = random.nextInt(10) < 9
          ? FakePaymentScenario.success
          : FakePaymentScenario.transferFailure;

      if (!mounted) return;

      // الانتقال إلى صفحة معالجة الدفع
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentProcessingPage(
            withdrawalId: withdrawalId,
            amount: widget.amount,
            scenario: scenario,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        title: const Text(
          'Confirm Withdrawal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.largeTextColor,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: AppColors.largeTextColor,
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Amount Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryDarkColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [
                    const Text(
                      'You are withdrawing',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 12),

                    FittedBox(
                      child: Text(
                        '${widget.amount.toStringAsFixed(2)} EGP',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Withdrawal Amount',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Withdrawal Details
              const Text(
                'Withdrawal Details',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.largeTextColor,
                ),
              ),

              const SizedBox(height: 15),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.borderColor,
                  ),
                ),

                child: Column(
                  children: [
                    _detailRow(
                      'Payment Provider',
                      widget.method.provider,
                    ),

                    const Divider(height: 25),

                    _detailRow(
                      'Account Holder',
                      widget.method.holderName.isEmpty
                          ? 'Not provided'
                          : widget.method.holderName,
                    ),

                    const Divider(height: 25),

                    _detailRow(
                      'Wallet Number',
                      widget.method.phoneNumber,
                    ),

                    const Divider(height: 25),

                    _detailRow(
                      'Withdrawal Amount',
                      '${widget.amount.toStringAsFixed(2)} EGP',
                      isAmount: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Information Card
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primaryColor,
                      size: 23,
                    ),

                    SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Please review your withdrawal details carefully. '
                            'Your request will be processed automatically '
                            'after confirmation.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.largeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Confirm Button
              PrimaryButton(
                text: 'Confirm Withdrawal',
                icon: Icons.check_circle_outline,
                isLoading: _submitting,
                onPressed: _confirm,
              ),

              const SizedBox(height: 15),

              // Cancel Button
              Center(
                child: TextButton(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.pop(context),

                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.subTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تفاصيل وسيلة السحب
  Widget _detailRow(
      String title,
      String value, {
        bool isAmount = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.subTextColor,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isAmount
                  ? AppColors.primaryColor
                  : AppColors.largeTextColor,
            ),
          ),
        ),
      ],
    );
  }
}
