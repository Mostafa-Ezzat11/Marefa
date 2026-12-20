import 'dart:math';

enum FakePaymentScenario { success, transferFailure, cardDeclined }

class PaymentResult {
  final bool success;
  final String transactionId;
  final String message;

  const PaymentResult({
    required this.success,
    required this.transactionId,
    required this.message,
  });
}

class FakePaymentGateway {
  Future<PaymentResult> processPayment({
    required FakePaymentScenario scenario,
  }) async {
    await Future.delayed(const Duration(seconds: 3));

    final transactionId =
        'TXN${DateTime.now().millisecondsSinceEpoch}'
        '${Random().nextInt(900) + 100}';

    switch (scenario) {
      case FakePaymentScenario.success:
        return PaymentResult(
          success: true,
          transactionId: transactionId,
          message: 'Your withdrawal was completed successfully.',
        );

      case FakePaymentScenario.transferFailure:
        return PaymentResult(
          success: false,
          transactionId: transactionId,
          message:
              'The transfer could not be completed. Please try again.',
        );

      case FakePaymentScenario.cardDeclined:
        return PaymentResult(
          success: false,
          transactionId: transactionId,
          message: 'The payment request was declined.',
        );
    }
  }
}
