import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../models/cafe_config.dart';
import '../../../models/category_model.dart';
import '../../../models/table_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cafe_providers.dart';

class OwnerSignupScreen extends ConsumerStatefulWidget {
  const OwnerSignupScreen({super.key});

  @override
  ConsumerState<OwnerSignupScreen> createState() => _OwnerSignupScreenState();
}

class _OwnerSignupScreenState extends ConsumerState<OwnerSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cafeIdCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _gstCtrl = TextEditingController(text: '5');
  final _tablesCtrl = TextEditingController(text: '6');
  final _pinCtrl = TextEditingController();
  bool _idManuallyEdited = false;
  bool _obscurePin = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cafeIdCtrl.dispose();
    _taglineCtrl.dispose();
    _addressCtrl.dispose();
    _upiCtrl.dispose();
    _gstCtrl.dispose();
    _tablesCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    if (_idManuallyEdited) return;
    final slug = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    _cafeIdCtrl.text = slug;
  }

  Future<void> _createCafe() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final cafeId = _cafeIdCtrl.text.trim().toLowerCase();
    final firestore = FirebaseFirestore.instance;
    final cafeRef = firestore.collection('cafes').doc(cafeId);

    try {
      final existing = await cafeRef.get();
      if (existing.exists) {
        setState(() {
          _errorMessage = 'Cafe ID "$cafeId" is already taken. Choose another.';
          _isLoading = false;
        });
        return;
      }

      final config = CafeConfig(
        id: cafeId,
        name: _nameCtrl.text.trim(),
        tagline: _taglineCtrl.text.trim().isEmpty
            ? 'Freshly crafted dishes & beverages'
            : _taglineCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        upiId: _upiCtrl.text.trim(),
        ownerPin: _pinCtrl.text.trim(),
        gstPercentage: double.parse(_gstCtrl.text.trim()),
        isAcceptingOrders: true,
      );

      final batch = firestore.batch();
      batch.set(cafeRef, config.toMap());

      final starterCategories = [
        const CategoryModel(id: 'starters', name: 'Starters', sortOrder: 1),
        const CategoryModel(id: 'mains', name: 'Mains', sortOrder: 2),
        const CategoryModel(id: 'beverages', name: 'Beverages', sortOrder: 3),
        const CategoryModel(id: 'desserts', name: 'Desserts', sortOrder: 4),
      ];
      for (final cat in starterCategories) {
        batch.set(cafeRef.collection('categories').doc(cat.id), cat.toMap());
      }

      final tableCount = int.parse(_tablesCtrl.text.trim()).clamp(1, 50);
      for (int i = 1; i <= tableCount; i++) {
        final table = TableModel(
          id: 'table_$i',
          tableNumber: i,
          label: 'Table $i',
          capacity: 4,
        );
        batch.set(cafeRef.collection('tables').doc(table.id), table.toMap());
      }

      await batch.commit();
      await ref.read(activeCafeIdProvider.notifier).setCafeId(cafeId);
      await ref.read(ownerAuthProvider.notifier).setLoggedIn(true);

      if (mounted) {
        context.go('/owner');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Failed to create cafe: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Register Your Cafe'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Set up your digital menu, tables & QR codes in seconds.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _nameCtrl,
                  onChanged: _onNameChanged,
                  decoration: const InputDecoration(
                    labelText: 'Cafe / Restaurant Name',
                    hintText: 'e.g. Velvet Brew',
                  ),
                  validator: (v) => Validators.requiredField(v, 'Cafe name'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _cafeIdCtrl,
                  onChanged: (_) => _idManuallyEdited = true,
                  decoration: const InputDecoration(
                    labelText: 'Unique Cafe ID (used in QR & Login)',
                    hintText: 'e.g. velvet_brew',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Cafe ID is required';
                    }
                    if (!RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(v.trim())) {
                      return 'Use 3-30 lowercase letters, numbers, or _';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _taglineCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tagline (optional)',
                    hintText: 'Artisanal Coffee & All-Day Kitchen',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Address (optional)',
                    hintText: 'Indiranagar, Bengaluru',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _upiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Merchant UPI ID',
                    hintText: 'velvetbrew@okaxis',
                  ),
                  validator: Validators.upiIdValidator,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _gstCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'GST (%)'),
                        validator: (v) => Validators.nonNegativeInt(v, 'GST'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _tablesCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Initial Tables',
                        ),
                        validator: (v) =>
                            Validators.positiveNumber(v, 'Tables'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _pinCtrl,
                  keyboardType: TextInputType.number,
                  obscureText: _obscurePin,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: 'Owner 4-Digit PIN',
                    counterText: '',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePin
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePin = !_obscurePin),
                    ),
                  ),
                  validator: Validators.pinValidator,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _errorMessage!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                ScanServeButton(
                  label: 'Create Cafe & Open Dashboard',
                  isLoading: _isLoading,
                  onPressed: _createCafe,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
