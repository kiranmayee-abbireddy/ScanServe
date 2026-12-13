import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/scanserve_button.dart';

class UpiPaymentSheet extends StatelessWidget {
  final String upiId;
  final String cafeName;
  final double amount;
  final VoidCallback onConfirmPaid;

  const UpiPaymentSheet({
    super.key,
    required this.upiId,
    required this.cafeName,
    required this.amount,
    required this.onConfirmPaid,
  });

  String get _upiUri {
    final encodedName = Uri.encodeComponent(cafeName);
    final amountStr = amount.toStringAsFixed(2);
    return 'upi://pay?pa=$upiId&pn=$encodedName&am=$amountStr&cu=INR';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Scan & Pay via UPI',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            cafeName,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: QrImageView(
              data: _upiUri,
              version: QrVersions.auto,
              size: 200,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.burgundyDark,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            CurrencyFormatter.format(amount),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.burgundy,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'UPI ID: $upiId',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          ScanServeButton(
            label: 'Confirm Payment & Place Order',
            icon: Icons.check_circle_outline_rounded,
            width: double.infinity,
            onPressed: () {
              Navigator.pop(context);
              onConfirmPaid();
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
