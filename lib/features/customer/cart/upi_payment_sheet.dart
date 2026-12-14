import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/scanserve_button.dart';

class UpiPaymentSheet extends StatefulWidget {
  final String upiId;
  final String cafeName;
  final double amount;
  final ValueChanged<String?> onConfirmPaid;

  const UpiPaymentSheet({
    super.key,
    required this.upiId,
    required this.cafeName,
    required this.amount,
    required this.onConfirmPaid,
  });

  @override
  State<UpiPaymentSheet> createState() => _UpiPaymentSheetState();
}

class _UpiPaymentSheetState extends State<UpiPaymentSheet> {
  final TextEditingController _txnController = TextEditingController();

  @override
  void dispose() {
    _txnController.dispose();
    super.dispose();
  }

  String get _upiUri {
    final encodedName = Uri.encodeComponent(widget.cafeName);
    final amountStr = widget.amount.toStringAsFixed(2);
    return 'upi://pay?pa=${widget.upiId}&pn=$encodedName&am=$amountStr&cu=INR';
  }

  Future<void> _openUpiApp() async {
    final uri = Uri.parse(_upiUri);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No UPI app found. Scan the QR code above instead.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        bottomInset + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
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
              'Scan or Open UPI App',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              widget.cafeName,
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
                size: 170,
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
            const SizedBox(height: AppSpacing.sm),
            Text(
              CurrencyFormatter.format(widget.amount),
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppColors.burgundy,
                  ),
            ),
            Text(
              'UPI ID: ${widget.upiId}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ScanServeButton(
              label: 'Open UPI App & Pay',
              icon: Icons.open_in_new_rounded,
              isOutlined: true,
              width: double.infinity,
              onPressed: _openUpiApp,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _txnController,
              decoration: const InputDecoration(
                labelText: 'UPI Transaction ID (optional)',
                hintText: 'e.g. 434812345678',
                prefixIcon: Icon(Icons.receipt_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ScanServeButton(
              label: 'Confirm Payment & Place Order',
              icon: Icons.check_circle_outline_rounded,
              width: double.infinity,
              onPressed: () {
                Navigator.pop(context);
                widget.onConfirmPaid(_txnController.text);
              },
            ),
          ],
        ),
      ),
    );
  }
}
