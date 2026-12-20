import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../constants.dart';
import '../widgets/primary_button.dart';
import 'payout_methods_page.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  Future<Map<String, dynamic>>? _statsFuture;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  StreamSubscription? _coursesSub;
  StreamSubscription? _withdrawalsSub;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return user.uid;
  }

  Query<Map<String, dynamic>> get _coursesQuery => _db
      .collection('instructor_courses')
      .where('instructorId', isEqualTo: _uid);

  CollectionReference<Map<String, dynamic>> get _withdrawalsRef =>
      _db.collection('users').doc(_uid).collection('withdrawals');

  @override
  void initState() {
    super.initState();

    _statsFuture = _loadEarningsStats();

    if (FirebaseAuth.instance.currentUser != null) {
      _coursesSub = _coursesQuery.snapshots().listen(
        (_) => _refreshData(),
        onError: (e) => debugPrint('Courses listener: $e'),
      );

      _withdrawalsSub = _withdrawalsRef.snapshots().listen(
        (_) => _refreshData(),
        onError: (e) => debugPrint('Withdrawals listener: $e'),
      );
    }
  }

  @override
  void dispose() {
    _coursesSub?.cancel();
    _withdrawalsSub?.cancel();

    super.dispose();
  }

  // ================= LOAD EARNINGS =================

  Future<Map<String, dynamic>> _loadEarningsStats() async {
    final coursesSnapshot = await _coursesQuery.get();
    final withdrawalsSnapshot = await _withdrawalsRef.get();

    double totalEarnings = 0;
    double thisMonth = 0;
    double pendingPayouts = 0;
    int totalSales = 0;
    double totalWithdrawn = 0;

    final now = DateTime.now();

    final monthStart = DateTime(now.year, now.month, 1);

    final nextMonth = DateTime(now.year, now.month + 1, 1);

    // ================= COURSES =================

    for (final doc in coursesSnapshot.docs) {
      final data = doc.data();

      final isFree = (data['isFree'] as bool?) ?? false;

      final price = (data['price'] as num?)?.toDouble() ?? 0.0;

      final studentsCount =
          (data['studentsCount'] as num?)?.toInt() ?? 0;

      // Total students across all courses
      totalSales += studentsCount;

      // Calculate course earnings
      if (!isFree && price > 0 && studentsCount > 0) {
        final courseEarnings = studentsCount * price;

        totalEarnings += courseEarnings;

        final createdAt = data['createdAt'];

        if (createdAt is Timestamp) {
          final courseDate = createdAt.toDate();

          if (!courseDate.isBefore(monthStart) &&
              courseDate.isBefore(nextMonth)) {
            thisMonth += courseEarnings;
          }
        }
      }
    }

    // ================= WITHDRAWALS =================

    for (final doc in withdrawalsSnapshot.docs) {
      final data = doc.data();

      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;

      final status = (data['status'] ?? '').toString().toLowerCase();

      if (status == 'pending') {
        pendingPayouts += amount;
      }

      debugPrint(
        'Withdrawal ${doc.id}: amount=$amount, status=$status',
      );

      if (!['rejected', 'failed', 'cancelled'].contains(status)) {
        totalWithdrawn += amount;
      }
    }

    // ================= AVAILABLE BALANCE =================

    final balance = totalEarnings - totalWithdrawn;

    return {
      'availableBalance': balance < 0 ? 0.0 : balance,
      'totalWithdrawn': totalWithdrawn,
      'totalEarnings': totalEarnings,
      'thisMonth': thisMonth,
      'pendingPayouts': pendingPayouts,
      'totalSales': totalSales,
    };
  }

  // ================= REFRESH DATA =================

  Future<void> _refreshData() async {
    if (!mounted) return;

    final newStatsFuture = _loadEarningsStats();

    setState(() {
      _statsFuture = newStatsFuture;
    });

    try {
      await newStatsFuture;
    } catch (e) {
      debugPrint('Refresh earnings error: $e');
    }
  }

  // ================= FORMAT MONEY =================

  String _formatMoney(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0.0;

    return 'EGP ${amount.toStringAsFixed(2)}';
  }

  // ================= STAT CARD =================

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

  // ================= BALANCE CARD =================

  Widget _balanceCard(
    double balance,
    double totalEarnings,
    double totalWithdrawn,
  ) {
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

          const SizedBox(height: 8),

          Text(
            'Earnings ${_formatMoney(totalEarnings)} - '
            'Withdrawn ${_formatMoney(totalWithdrawn)}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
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
                await _refreshData();
              }
            },
          ),
        ],
      ),
    );
  }

  // ================= BALANCE SECTION =================

  Widget _balanceSection() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _statsFuture,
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

                TextButton(
                  onPressed: _refreshData,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        final stats = snapshot.data ?? <String, dynamic>{};

        final balance =
            (stats['availableBalance'] as num?)?.toDouble() ?? 0.0;

        final totalEarnings =
            (stats['totalEarnings'] as num?)?.toDouble() ?? 0.0;

        final totalWithdrawn =
            (stats['totalWithdrawn'] as num?)?.toDouble() ?? 0.0;

        return _balanceCard(balance, totalEarnings, totalWithdrawn);
      },
    );
  }

  // ================= OVERVIEW SECTION =================

  Widget _overviewSection() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _statsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Column(
            children: [
              const Text(
                'Could not load earnings statistics.',
                style: TextStyle(color: Colors.red),
              ),

              TextButton(
                onPressed: _refreshData,
                child: const Text('Try Again'),
              ),
            ],
          );
        }

        final stats = snapshot.data ?? <String, dynamic>{};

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
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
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
                      value: _formatMoney(stats['totalEarnings']),
                      icon: Icons.trending_up,
                    );

                  case 1:
                    return _statCard(
                      title: 'This Month',
                      value: _formatMoney(stats['thisMonth']),
                      icon: Icons.calendar_month,
                      iconColor: AppColors.orangeColor,
                    );

                  case 2:
                    return _statCard(
                      title: 'Pending Payouts',
                      value: _formatMoney(stats['pendingPayouts']),
                      icon: Icons.hourglass_bottom,
                      iconColor: AppColors.orangeColor,
                    );

                  default:
                    return _statCard(
                      title: 'Total Students',
                      value: '${stats['totalSales'] ?? 0}',
                      icon: Icons.people_outline,
                    );
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ================= WITHDRAWAL HISTORY =================

  void _openWithdrawalHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const PayoutMethodsPage(showHistoryInitially: true),
      ),
    );
  }

  // ================= BUILD =================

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
        onRefresh: _refreshData,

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
                side: const BorderSide(color: AppColors.primaryColor),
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
