import 'package:flutter/material.dart';

import '../../constants.dart';
import '../models/payout_method.dart';
import '../services/payout_storage.dart';
import '../widgets/primary_button.dart';

class AddPayoutMethodPage extends StatefulWidget {
  const AddPayoutMethodPage({super.key});

  @override
  State<AddPayoutMethodPage> createState() =>
      _AddPayoutMethodPageState();
}

class _AddPayoutMethodPageState extends State<AddPayoutMethodPage> {
  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _phoneController = TextEditingController();

  final PayoutStorage _storage = PayoutStorage();

  String _provider = 'Vodafone Cash';
  bool _isDefault = false;
  bool _saving = false;

  final List<String> _providers = [
    'Vodafone Cash',
    'Etisalat Cash',
    'Orange Cash',
    'WE Pay',
  ];

  @override
  void dispose() {
    _holderController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveMethod() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final method = PayoutMethod(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        provider: _provider,
        holderName: _holderController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        isDefault: _isDefault,
      );

      await _storage.saveMethod(method);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payout method added successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save payout method: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primaryColor),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryColor,
          width: 1.5,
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
          'Add Payout Method',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.security_rounded,
                    color: AppColors.primaryColor,
                    size: 30,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      'Add your wallet details to receive your withdrawals securely.',
                      style: TextStyle(
                        color: AppColors.primaryDarkColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text(
              'Wallet Provider',
              style: TextStyle(
                color: AppColors.largeTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              initialValue: _provider,
              decoration: _decoration(
                label: '',
                hint: 'Select wallet provider',
                icon: Icons.account_balance_wallet_outlined,
              ),
              items: _providers.map((provider) {
                return DropdownMenuItem(
                  value: provider,
                  child: Text(provider),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _provider = value);
              },
            ),

            const SizedBox(height: 20),
            const Text(
              'Account Holder',
              style: TextStyle(
                color: AppColors.largeTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _holderController,
              textCapitalization: TextCapitalization.words,
              decoration: _decoration(
                label: 'Full Name',
                hint: 'Enter account holder name',
                icon: Icons.person_outline,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter account holder name.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),
            const Text(
              'Wallet Number',
              style: TextStyle(
                color: AppColors.largeTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              decoration: _decoration(
                label: 'Mobile Number',
                hint: '01xxxxxxxxx',
                icon: Icons.phone_android_outlined,
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone)) {
                  return 'Enter a valid Egyptian mobile number.';
                }
                return null;
              },
            ),

            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _isDefault,
                activeColor: AppColors.primaryColor,
                title: const Text(
                  'Set as default payout method',
                  style: TextStyle(
                    color: AppColors.largeTextColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                onChanged: (value) {
                  setState(() => _isDefault = value ?? false);
                },
              ),
            ),

            const SizedBox(height: 28),
            PrimaryButton(
              text: 'Save Payout Method',
              icon: Icons.check_circle_outline,
              isLoading: _saving,
              onPressed: _saveMethod,
            ),
          ],
        ),
      ),
    );
  }
}
