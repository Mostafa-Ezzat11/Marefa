import 'package:flutter/material.dart';

import '../../constants.dart';
import '../models/payout_method.dart';
import '../models/withdrawal.dart';
import '../services/payout_storage.dart';
import 'add_payout_method_page.dart';
import 'withdrawal_confirmation_page.dart';
import '../widgets/primary_button.dart';

class PayoutMethodsPage extends StatefulWidget {
  final bool showHistoryInitially;

  const PayoutMethodsPage({
    super.key,
    this.showHistoryInitially = false,
  });

  @override
  State<PayoutMethodsPage> createState() => _PayoutMethodsPageState();
}

class _PayoutMethodsPageState extends State<PayoutMethodsPage> {
  final PayoutStorage _storage = PayoutStorage();
  final TextEditingController _amountController =
      TextEditingController();

  List<PayoutMethod> _methods = [];
  List<Withdrawal> _withdrawals = [];

  String? _selectedId;
  double _balance = 0;
  bool _loading = true;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _showHistory = widget.showHistoryInitially;
    _loadData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      await _storage.initializeDemoBalance();

      final results = await Future.wait([
        _storage.getBalance(),
        _storage.getMethods(),
        _storage.getWithdrawals(),
      ]);

      if (!mounted) return;

      final methods = results[1] as List<PayoutMethod>;
      final defaultMethods = methods
          .where((method) => method.isDefault)
          .toList();

      setState(() {
        _balance = results[0] as double;
        _methods = methods;
        _withdrawals = results[2] as List<Withdrawal>;

        if (_selectedId == null ||
            !methods.any((method) => method.id == _selectedId)) {
          _selectedId = defaultMethods.isNotEmpty
              ? defaultMethods.first.id
              : (methods.isNotEmpty ? methods.first.id : null);
        }

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load data: $e')),
      );
    }
  }

  Future<void> _addMethod() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddPayoutMethodPage()),
    );

    if (result == true) _loadData();
  }

  Future<void> _deleteMethod(PayoutMethod method) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete payout method?'),
        content: Text(
          'Remove ${method.provider} from your payout methods?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _storage.deleteMethod(method.id);
      if (_selectedId == method.id) _selectedId = null;
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  Future<void> _continueWithdrawal() async {
    final amount = double.tryParse(_amountController.text.trim());

    if (_selectedId == null) {
      _showMessage('Please select a payout method.');
      return;
    }

    if (amount == null || amount <= 0) {
      _showMessage('Please enter a valid amount.');
      return;
    }

    if (amount > _balance) {
      _showMessage('Your balance is not enough for this withdrawal.');
      return;
    }

    final method = _methods.firstWhere(
      (item) => item.id == _selectedId,
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WithdrawalConfirmationPage(
          amount: amount,
          method: method,
        ),
      ),
    );

    if (mounted) _loadData();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _sectionTitle(String title, {Widget? action}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.largeTextColor,
            ),
          ),
        ),
        ?action,
      ],
    );
  }

  Widget _methodCard(PayoutMethod method) {
    final selected = _selectedId == method.id;

    return GestureDetector(
      onTap: () => setState(() => _selectedId = method.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? AppColors.primaryColor
                : AppColors.borderColor,
            width: selected ? 1.7 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.provider,
                    style: const TextStyle(
                      color: AppColors.largeTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    method.displayDetails,
                    style: const TextStyle(
                      color: AppColors.subTextColor,
                      fontSize: 13,
                    ),
                  ),
                  if (method.isDefault)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Default method',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primaryColor,
              )
            else
              const Icon(
                Icons.circle_outlined,
                color: AppColors.subTextColor,
              ),
            IconButton(
              onPressed: () => _deleteMethod(method),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(Withdrawal withdrawal) {
    final isSuccess = withdrawal.status.toLowerCase() == 'success';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                (isSuccess
                        ? AppColors.primaryColor
                        : AppColors.orangeColor)
                    .withValues(alpha: 0.12),
            child: Icon(
              isSuccess ? Icons.check_circle_outline : Icons.history,
              color: isSuccess
                  ? AppColors.primaryColor
                  : AppColors.orangeColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  withdrawal.provider,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.largeTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  withdrawal.status,
                  style: const TextStyle(
                    color: AppColors.subTextColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'EGP ${withdrawal.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.largeTextColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Payout Methods',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            )
          : RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.primaryDarkColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available Balance',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'EGP ${_balance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  _sectionTitle(
                    'Payout Methods',
                    action: TextButton.icon(
                      onPressed: _addMethod,
                      icon: const Icon(Icons.add),
                      label: const Text('Add New'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),

                  if (_methods.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.borderColor,
                        ),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 38,
                            color: AppColors.primaryColor,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No payout methods yet',
                            style: TextStyle(
                              color: AppColors.largeTextColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Add a wallet to receive your payouts.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.subTextColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._methods.map(_methodCard),

                  const SizedBox(height: 22),
                  _sectionTitle('Withdrawal Amount'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                    decoration: InputDecoration(
                      hintText: 'Enter amount',
                      prefixText: 'EGP ',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.borderColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.borderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  PrimaryButton(
                    text: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _continueWithdrawal,
                  ),
                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: _sectionTitle('Withdrawal History'),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(
                            () => _showHistory = !_showHistory,
                          );
                        },
                        child: Text(
                          _showHistory ? 'Hide' : 'View',
                          style: const TextStyle(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_showHistory) ...[
                    const SizedBox(height: 10),
                    if (_withdrawals.isEmpty)
                      const Text(
                        'No withdrawal history yet.',
                        style: TextStyle(
                          color: AppColors.subTextColor,
                        ),
                      )
                    else
                      ..._withdrawals.map(_historyCard),
                  ],
                ],
              ),
            ),
    );
  }
}
