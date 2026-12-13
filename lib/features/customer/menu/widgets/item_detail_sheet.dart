import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dietary_indicator.dart';
import '../../../../core/widgets/scanserve_button.dart';
import '../../../../models/menu_item_model.dart';
import '../../../../providers/cart_provider.dart';

class ItemDetailSheet extends ConsumerStatefulWidget {
  final MenuItemModel item;

  const ItemDetailSheet({super.key, required this.item});

  @override
  ConsumerState<ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends ConsumerState<ItemDetailSheet> {
  final Set<AddonOption> _selectedAddons = {};
  final TextEditingController _notesController = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _unitPrice =>
      widget.item.price +
      _selectedAddons.fold(0.0, (sum, a) => sum + a.price);

  double get _totalPrice => _unitPrice * _quantity;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Photo Header
            if (widget.item.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusXl),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.item.imageUrl,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DietaryIndicator(isVeg: widget.item.isVeg),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.item.prepTimeMinutes} mins prep',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    widget.item.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.item.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  if (widget.item.addons.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Customize with Add-ons',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ...widget.item.addons.map((addon) {
                      final isSelected = _selectedAddons.contains(addon);
                      return CheckboxListTile(
                        value: isSelected,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.burgundy,
                        title: Text(
                          addon.name,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        secondary: Text(
                          addon.price > 0
                              ? '+${CurrencyFormatter.format(addon.price)}'
                              : 'Free',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(color: AppColors.burgundy),
                        ),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedAddons.add(addon);
                            } else {
                              _selectedAddons.remove(addon);
                            }
                          });
                        },
                      );
                    }),
                  ],

                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Special Instructions (optional)',
                      hintText: 'e.g. Less spicy, extra crispy...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Quantity + Add to Cart
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded, size: 18),
                            ),
                            Text(
                              '$_quantity',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            IconButton(
                              onPressed: () => setState(() => _quantity++),
                              icon: const Icon(Icons.add_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: ScanServeButton(
                          label:
                              'Add • ${CurrencyFormatter.format(_totalPrice)}',
                          onPressed: () async {
                            await ref.read(cartProvider.notifier).addItem(
                                  menuItem: widget.item,
                                  selectedAddons: _selectedAddons.toList(),
                                  quantity: _quantity,
                                  specialInstructions: _notesController.text,
                                );
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Added ${widget.item.name} to your order'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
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
