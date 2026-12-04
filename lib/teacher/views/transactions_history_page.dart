
import 'package:flutter/material.dart';

import '../models/withdrawal.dart';
import '../services/payout_storage.dart';

class TransactionsHistoryPage extends StatefulWidget {
  const TransactionsHistoryPage({super.key});

  @override
  State<TransactionsHistoryPage> createState() =>
      _TransactionsHistoryPageState();
}

class _TransactionsHistoryPageState
    extends State<TransactionsHistoryPage> {
  final PayoutStorage _storage = PayoutStorage();

  late Future<List<Withdrawal>> _future;

  @override
  void initState() {
    super.initState();
    _future = _storage.getWithdrawals();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _storage.getWithdrawals();
    });
    await _future;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
        return const Color(0xFF159B68);
      case 'failed':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'success':
        return Icons.check_circle_outline;
      case 'failed':
        return Icons.cancel_outlined;
      default:
        return Icons.access_time;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    final d = date.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();

    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');

    return '$day/$month/$year  $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text('Withdrawal History'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Withdrawal>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  const Icon(Icons.error_outline, size: 45),
                  const SizedBox(height: 12),
                  Center(
                    child: Text('Error: ${snapshot.error}'),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _refresh,
                      child: const Text('Try again'),
                    ),
                  ),
                ],
              );
            }

            final withdrawals = snapshot.data ?? [];

            if (withdrawals.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 140),
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 55,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 14),
                  Center(
                    child: Text(
                      'No withdrawal transactions yet',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 7),
                  Center(
                    child: Text(
                      'Your withdrawal history will appear here.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: withdrawals.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = withdrawals[index];
                final color = _statusColor(item.status);

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFEAECF2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 43,
                            width: 43,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0EFFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Color(0xFF5B55D9),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.provider,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.phoneNumber.length >= 4
                                      ? '•••• ${item.phoneNumber.substring(item.phoneNumber.length - 4)}'
                                      : item.phoneNumber,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'EGP ${item.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Icon(
                            _statusIcon(item.status),
                            size: 17,
                            color: color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.status,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatDate(item.createdAt),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      if (item.transactionId.isNotEmpty) ...[
                        const Divider(height: 22),
                        SelectableText(
                          'Transaction ID: ${item.transactionId}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      if (item.message.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          item.message,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
