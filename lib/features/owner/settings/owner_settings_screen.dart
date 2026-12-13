import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../models/cafe_config.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/firebase_providers.dart';

class OwnerSettingsScreen extends ConsumerStatefulWidget {
  const OwnerSettingsScreen({super.key});

  @override
  ConsumerState<OwnerSettingsScreen> createState() =>
      _OwnerSettingsScreenState();
}

class _OwnerSettingsScreenState extends ConsumerState<OwnerSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  bool _initialized = false;
  bool _isAccepting = true;
  RevenuePolicy _revenuePolicy = RevenuePolicy.completedOnly;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _upiCtrl.dispose();
    _gstCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _syncFromConfig(CafeConfig config) {
    if (_initialized) return;
    _nameCtrl.text = config.name;
    _upiCtrl.text = config.upiId;
    _gstCtrl.text = config.gstPercentage.toStringAsFixed(0);
    _pinCtrl.text = config.ownerPin;
    _isAccepting = config.isAcceptingOrders;
    _revenuePolicy = config.revenuePolicy;
    _initialized = true;
  }

  Future<void> _save(CafeConfig current) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final updated = current.copyWith(
        name: _nameCtrl.text.trim(),
        upiId: _upiCtrl.text.trim(),
        gstPercentage: double.parse(_gstCtrl.text.trim()),
        ownerPin: _pinCtrl.text.trim(),
        isAcceptingOrders: _isAccepting,
        revenuePolicy: _revenuePolicy,
      );
      await ref.read(firebaseServiceProvider).updateCafeConfig(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved to Firebase')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(cafeConfigProvider).value ??
        CafeConfig.defaultDemo();
    _syncFromConfig(config);

    return Form(
      key: _formKey,
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Accepting New Orders'),
            subtitle: const Text('Pause customer ordering during rush hours'),
            value: _isAccepting,
            activeThumbColor: AppColors.burgundy,
            onChanged: (v) => setState(() => _isAccepting = v),
          ),
          const Divider(height: 24),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Cafe Name'),
            validator: (v) => Validators.requiredField(v, 'Cafe name'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _upiCtrl,
            decoration: const InputDecoration(labelText: 'Merchant UPI ID'),
            validator: Validators.upiIdValidator,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _gstCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'GST Percentage (%)'),
            validator: (v) => Validators.nonNegativeInt(v, 'GST'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _pinCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(
              labelText: 'Owner 4-Digit PIN',
              counterText: '',
            ),
            validator: Validators.pinValidator,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<RevenuePolicy>(
            initialValue: _revenuePolicy,
            decoration: const InputDecoration(labelText: 'Revenue Policy'),
            items: const [
              DropdownMenuItem(
                value: RevenuePolicy.completedOnly,
                child: Text('Completed Orders Only'),
              ),
              DropdownMenuItem(
                value: RevenuePolicy.paidAndCompleted,
                child: Text('Paid & Completed Orders'),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _revenuePolicy = val);
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          ScanServeButton(
            label: 'Save Settings',
            isLoading: _isSaving,
            onPressed: () => _save(config),
          ),
        ],
      ),
    );
  }
}
