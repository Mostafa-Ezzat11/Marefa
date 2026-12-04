
import 'package:flutter/material.dart';

import '../../constants.dart';
import '../services/payout_storage.dart';
import '../widgets/primary_button.dart';
import 'payout_methods_page.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  final PayoutStorage _storage = PayoutStorage();

  Future<double>? _balanceFuture;

  @override
  void initState() {
    super.initState();
    _balanceFuture = _initializeBalance();
  }

  Future<double> _initializeBalance() async {
    await _storage.initializeDemoBalance();
    return _storage.getBalance();
  }

  Future<void> _refreshBalance() async {
    final newFuture = _initializeBalance();

    if (!mounted) return;

    setState(() {
      _balanceFuture = newFuture;
    });

    try {
      await newFuture;
    } catch (_) {
      // يعرض FutureBuilder رسالة الخطأ.
    }
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    Color? iconColor,
  }) {
    final color = iconColor ?? AppColors.primaryColor;

    return Container(
      width: double.infinity,
      height: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(

              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                color: AppColors.largeTextColor,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.subTextColor,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCard(double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryColor,
            AppColors.primaryDarkColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDarkColor.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 23,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Available Balance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'EGP',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              balance.toStringAsFixed(2),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            text: 'Withdraw Money',
            icon: Icons.arrow_upward_rounded,
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PayoutMethodsPage(),
                ),
              );

              if (mounted) {
                await _refreshBalance();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _balanceSection() {
    return FutureBuilder<double>(
      future: _balanceFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 190,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const CircularProgressIndicator(
              color: Colors.white,
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 30,
                ),
                const SizedBox(height: 10),
                Text(
                  'Could not load balance:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _refreshBalance,
                  child: const Text(
                    'Try Again',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return _balanceCard(snapshot.data ?? 0);
      },
    );
  }

  Widget _overviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 155,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            switch (index) {
              case 0:
                return _statCard(
                  title: 'Total Earnings',
                  value: 'EGP 2,480',
                  icon: Icons.trending_up,
                );

              case 1:
                return _statCard(
                  title: 'This Month',
                  value: 'EGP 680',
                  icon: Icons.calendar_month,
                  iconColor: AppColors.orangeColor,
                );

              case 2:
                return _statCard(
                  title: 'Pending Payouts',
                  value: 'EGP 320',
                  icon: Icons.hourglass_bottom,
                  iconColor: AppColors.orangeColor,
                );

              default:
                return _statCard(
                  title: 'Total Sales',
                  value: '52',
                  icon: Icons.shopping_bag_outlined,
                );
            }
          },
        ),
      ],
    );
  }

  void _openWithdrawalHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PayoutMethodsPage(
          showHistoryInitially: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        title: const Text(
          'Earnings',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      body: RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: _refreshBalance,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Your earnings',
              style: TextStyle(
                color: AppColors.largeTextColor,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Track your income and manage your withdrawals.',
              style: TextStyle(
                color: AppColors.subTextColor,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            _balanceSection(),

            const SizedBox(height: 26),

            _overviewSection(),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: _openWithdrawalHistory,
              icon: const Icon(Icons.receipt_long),
              label: const Text('View Withdrawal History'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                side: const BorderSide(
                  color: AppColors.primaryColor,
                ),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
