import 'package:flutter/material.dart';

import '../../constants.dart';
import '../widgets/primary_button.dart';

class WithdrawalResultPage extends StatelessWidget {
  final bool success;
  final double amount;
  final String transactionId;
  final String message;

  const WithdrawalResultPage({
    super.key,
    required this.success,
    required this.amount,
    required this.transactionId,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final resultColor = success
        ? AppColors.primaryColor
        : AppColors.orangeColor;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Withdrawal Result',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  color: resultColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  success
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  color: resultColor,
                  size: 67,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                success
                    ? 'Withdrawal Successful!'
                    : 'Withdrawal Failed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: success
                      ? AppColors.primaryDarkColor
                      : AppColors.largeTextColor,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.subTextColor,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Withdrawal Amount',
                      style: TextStyle(
                        color: AppColors.subTextColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'EGP ${amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.largeTextColor,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (transactionId.isNotEmpty) ...[
                      const Divider(
                        height: 30,
                        color: AppColors.borderColor,
                      ),
                      const Text(
                        'Transaction ID',
                        style: TextStyle(
                          color: AppColors.subTextColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 7),
                      SelectableText(
                        transactionId,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primaryDarkColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Divider(
                      height: 30,
                      color: AppColors.borderColor,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          success
                              ? Icons.check_circle_outline
                              : Icons.info_outline,
                          size: 18,
                          color: resultColor,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          success ? 'Successful' : 'Not Completed',
                          style: TextStyle(
                            color: resultColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              PrimaryButton(
                text: 'Back to Earnings',
                icon: Icons.arrow_back_rounded,
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
