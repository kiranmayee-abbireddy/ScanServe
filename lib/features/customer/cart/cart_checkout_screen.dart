import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/dietary_indicator.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../models/order_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/firebase_providers.dart';
import '../../../providers/order_providers.dart';
import 'upi_payment_sheet.dart';

class CartCheckoutScreen extends ConsumerStatefulWidget {
  const CartCheckoutScreen({super.key});

  @override
  ConsumerState<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends ConsumerState<CartCheckoutScreen> {
  final TextEditingController _nameController = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.upi;
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder([String? transactionId]) async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    setState(() => _isPlacingOrder = true);
    try {
      final tableNumber = ref.read(activeTableProvider) ?? 5;
      final deviceId =
          ref.read(localStorageServiceProvider).getOrCreateDeviceId();
      final order = await ref.read(firebaseServiceProvider).createOrder(
            tableNumber: tableNumber,
            deviceId: deviceId,
            customerName: _nameController.text,
            cartItems: cart,
            paymentMethod: _paymentMethod,
            transactionId: transactionId,
          );
      await ref.read(activeOrderIdProvider.notifier).setOrderId(order.id);
      await ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        context.go('/tracking');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final cafeConfig = ref.watch(cafeConfigProvider).value;
    final gstRate = cafeConfig?.gstPercentage ?? 5.0;
    final gstAmount =
        double.parse((subtotal * (gstRate / 100.0)).toStringAsFixed(2));
    final total = double.parse((subtotal + gstAmount).toStringAsFixed(2));
    final tableNumber = ref.watch(activeTableProvider) ?? 5;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text('Your Order • Table $tableNumber'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: cart.isEmpty
          ? ScanServeEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              subtitle: 'Add delicious tiffins or filter coffee from the menu.',
              actionLabel: 'Browse Menu',
              onAction: () => context.pop(),
            )
          : ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Cart Items
                ...cart.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: DietaryIndicator(isVeg: item.menuItem.isVeg),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.menuItem.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (item.selectedAddons.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    item.selectedAddons
                                        .map((a) => a.name)
                                        .join(', '),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              if (item.specialInstructions.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    'Note: ${item.specialInstructions}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                CurrencyFormatter.format(item.totalPrice),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(color: AppColors.burgundy),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.remove_rounded, size: 16),
                                onPressed: () => ref
                                    .read(cartProvider.notifier)
                                    .updateQuantity(
                                      item.cartItemId,
                                      item.quantity - 1,
                                    ),
                              ),
                              Text(
                                '${item.quantity}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.add_rounded, size: 16),
                                onPressed: () => ref
                                    .read(cartProvider.notifier)
                                    .updateQuantity(
                                      item.cartItemId,
                                      item.quantity + 1,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: AppSpacing.md),

                // Customer Name
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Your Name (optional)',
                    hintText: 'e.g. Aarav',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Payment Method
                Text(
                  'Payment Method',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: _PaymentOptionCard(
                        title: 'UPI QR',
                        subtitle: 'Instant Pay',
                        icon: Icons.qr_code_2_rounded,
                        isSelected: _paymentMethod == PaymentMethod.upi,
                        onTap: () =>
                            setState(() => _paymentMethod = PaymentMethod.upi),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PaymentOptionCard(
                        title: 'Pay at Counter',
                        subtitle: 'Cash / Card',
                        icon: Icons.payments_outlined,
                        isSelected: _paymentMethod == PaymentMethod.cash,
                        onTap: () =>
                            setState(() => _paymentMethod = PaymentMethod.cash),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // Bill Summary
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _BillRow('Item Subtotal', CurrencyFormatter.format(subtotal)),
                      const SizedBox(height: 6),
                      _BillRow(
                        'GST (${gstRate.toStringAsFixed(0)}%)',
                        CurrencyFormatter.format(gstAmount),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Divider(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Payable',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            CurrencyFormatter.format(total),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.burgundy),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ScanServeButton(
                  label: _paymentMethod == PaymentMethod.upi
                      ? 'Proceed to UPI ${CurrencyFormatter.format(total)}'
                      : 'Place Order ${CurrencyFormatter.format(total)}',
                  isLoading: _isPlacingOrder,
                  onPressed: () {
                    if (_paymentMethod == PaymentMethod.upi) {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => UpiPaymentSheet(
                          upiId: cafeConfig?.upiId ?? 'srisaitiffin@okaxis',
                          cafeName:
                              cafeConfig?.name ?? 'Sri Sai Tiffin Center',
                          amount: total,
                          onConfirmPaid: (txnId) => _submitOrder(txnId),
                        ),
                      );
                    } else {
                      _submitOrder();
                    }
                  },
                ),
              ),
            ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.burgundyTint : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.burgundy : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.burgundy : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isSelected
                              ? AppColors.burgundyDark
                              : AppColors.textPrimary,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;

  const _BillRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
