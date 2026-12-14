import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dietary_indicator.dart';
import '../../../../core/widgets/scanserve_badge.dart';
import '../../../../core/widgets/scanserve_shimmer.dart';
import '../../../../models/menu_item_model.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final VoidCallback onTap;
  final VoidCallback? onQuickAdd;

  const MenuItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    final available = item.isAvailable;

    return GestureDetector(
      onTap: available ? onTap : null,
      child: Opacity(
        opacity: available ? 1.0 : 0.58,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DietaryIndicator(isVeg: item.isVeg),
                        if (item.isBestseller) ...[
                          const SizedBox(width: 8),
                          const ScanServeBadge(
                            label: 'BESTSELLER',
                            backgroundColor: AppColors.goldLight,
                            textColor: AppColors.textPrimary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(item.price),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.burgundy,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (item.addons.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Customizable',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.goldDark,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // Food Photo + Add Button
              SizedBox(
                width: 112,
                child: Column(
                  children: [
                    Hero(
                      tag: 'dish_${item.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        child: item.imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: item.imageUrl,
                                width: 112,
                                height: 98,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => const ScanServeShimmer(
                                  width: 112,
                                  height: 98,
                                ),
                                errorWidget: (_, _, _) => _fallbackImage(),
                              )
                            : _fallbackImage(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (!available)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Sold Out',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.error,
                                  ),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: item.addons.isEmpty ? onQuickAdd : onTap,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            side: const BorderSide(
                              color: AppColors.burgundy,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusSm),
                            ),
                          ),
                          child: Text(
                            item.addons.isEmpty ? 'ADD' : 'CUSTOMIZE',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.burgundy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackImage() {
    return Container(
      width: 112,
      height: 98,
      color: AppColors.cream,
      child: const Icon(
        Icons.restaurant_rounded,
        color: AppColors.burgundy,
        size: 28,
      ),
    );
  }
}
