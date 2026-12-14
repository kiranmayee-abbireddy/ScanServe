import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/dietary_indicator.dart';
import '../../../core/widgets/dish_image.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../core/widgets/scanserve_error_state.dart';
import '../../../core/widgets/scanserve_shimmer.dart';
import '../../../models/category_model.dart';
import '../../../models/menu_item_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/firebase_providers.dart';

class OwnerMenuScreen extends ConsumerWidget {
  const OwnerMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(menuItemsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.burgundy,
        foregroundColor: AppColors.ivory,
        onPressed: () => _openItemForm(
          context,
          ref,
          categories: categoriesAsync.value ?? [],
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Dish'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Toggle availability or edit dishes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TextButton.icon(
                  onPressed: () => _openCategoryManager(context, ref),
                  icon: const Icon(Icons.category_outlined, size: 18),
                  label: const Text('Categories'),
                ),
              ],
            ),
          ),
          Expanded(
            child: menuAsync.when(
              loading: () => ListView.separated(
                padding: AppSpacing.screenPadding,
                itemCount: 5,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, _) => const ScanServeShimmer(height: 88),
              ),
              error: (err, _) => ScanServeErrorState(
                message: err.toString(),
                onRetry: () => ref.invalidate(menuItemsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const ScanServeEmptyState(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'Menu is empty',
                    subtitle: 'Tap "Add Dish" to create your first menu item.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    88,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          DietaryIndicator(isVeg: item.isVeg),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  CurrencyFormatter.format(item.price),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: AppColors.burgundy),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: item.isAvailable,
                            activeThumbColor: AppColors.burgundy,
                            onChanged: (val) {
                              ref
                                  .read(firebaseServiceProvider)
                                  .toggleMenuItemAvailability(item.id, val);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _openItemForm(
                              context,
                              ref,
                              existing: item,
                              categories: categoriesAsync.value ?? [],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openItemForm(
    BuildContext context,
    WidgetRef ref, {
    MenuItemModel? existing,
    required List<CategoryModel> categories,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(0) : '',
    );
    String uploadedImage = existing?.imageUrl ?? '';
    String selectedCatId = existing?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : 'tiffins');
    bool isVeg = existing?.isVeg ?? true;
    bool isBestseller = existing?.isBestseller ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? 'Add New Dish' : 'Edit Dish',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Dish Name'),
                    validator: (v) => Validators.requiredField(v, 'Dish name'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (₹)'),
                    validator: (v) => Validators.positiveNumber(v, 'Price'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (categories.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: categories.any((c) => c.id == selectedCatId)
                          ? selectedCatId
                          : categories.first.id,
                      dropdownColor: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      iconEnabledColor: AppColors.burgundy,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categories
                          .map((c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCatId = val);
                        }
                      },
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 600,
                        maxHeight: 600,
                        imageQuality: 70,
                      );
                      if (picked != null) {
                        final bytes = await picked.readAsBytes();
                        setModalState(() {
                          uploadedImage =
                              'data:image/jpeg;base64,${base64Encode(bytes)}';
                        });
                      }
                    },
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(
                      uploadedImage.isEmpty
                          ? 'Upload Dish Photo'
                          : 'Change Dish Photo',
                    ),
                  ),
                  if (uploadedImage.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: DishImage(
                        imageUrl: uploadedImage,
                        height: 120,
                        width: double.infinity,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Vegetarian'),
                    value: isVeg,
                    activeThumbColor: AppColors.veg,
                    onChanged: (v) => setModalState(() => isVeg = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Bestseller'),
                    value: isBestseller,
                    activeThumbColor: AppColors.gold,
                    onChanged: (v) => setModalState(() => isBestseller = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ScanServeButton(
                    label: existing == null ? 'Save Dish' : 'Update Dish',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final item = MenuItemModel(
                        id: existing?.id ?? '',
                        categoryId: selectedCatId,
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        price: double.parse(priceCtrl.text.trim()),
                        imageUrl: uploadedImage,
                        isVeg: isVeg,
                        isAvailable: existing?.isAvailable ?? true,
                        isBestseller: isBestseller,
                        prepTimeMinutes: existing?.prepTimeMinutes ?? 10,
                        addons: existing?.addons ?? const [],
                      );
                      await ref
                          .read(firebaseServiceProvider)
                          .saveMenuItem(item);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openCategoryManager(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Consumer(
          builder: (ctx, ref, _) {
            final cats = ref.watch(categoriesProvider).value ?? [];
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Manage Categories',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'New category name',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        await ref.read(firebaseServiceProvider).saveCategory(
                              CategoryModel(
                                id: '',
                                name: nameCtrl.text.trim(),
                                sortOrder: cats.length + 1,
                              ),
                            );
                        nameCtrl.clear();
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ...cats.map((c) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(c.name),
                      trailing: Switch(
                        value: c.isActive,
                        activeThumbColor: AppColors.burgundy,
                        onChanged: (val) {
                          ref
                              .read(firebaseServiceProvider)
                              .saveCategory(c.copyWith(isActive: val));
                        },
                      ),
                    )),
              ],
            );
          },
        ),
      ),
    );
  }
}
