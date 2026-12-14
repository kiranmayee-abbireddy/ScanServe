import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../providers/cafe_providers.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _handledScan = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _selectTable(int tableNumber, {String cafeId = 'maison_roast'}) async {
    if (_handledScan) return;
    _handledScan = true;
    await ref.read(activeCafeIdProvider.notifier).setCafeId(cafeId);
    await ref.read(activeTableProvider.notifier).setTable(tableNumber);
    if (mounted) {
      context.go('/menu');
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handledScan) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final parsed = _parseQr(raw);
      if (parsed != null) {
        _selectTable(parsed.$2, cafeId: parsed.$1);
        break;
      }
    }
  }

  (String, int)? _parseQr(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('scanserve://cafe/')) {
      final parts = trimmed.replaceFirst('scanserve://cafe/', '').split('/table/');
      if (parts.length == 2) {
        final table = int.tryParse(parts[1]);
        if (table != null && parts[0].isNotEmpty) {
          return (parts[0], table);
        }
      }
    }
    if (trimmed.startsWith('scanserve://table/')) {
      final numStr = trimmed.replaceFirst('scanserve://table/', '');
      final table = int.tryParse(numStr);
      if (table != null) return ('maison_roast', table);
    }
    final plain = int.tryParse(trimmed);
    if (plain != null) return ('maison_roast', plain);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Scan Table QR'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Point your camera at the QR code on your table to start ordering.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),

              // Camera Viewfinder
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _scannerController,
                        onDetect: _onDetect,
                        errorBuilder: (context, error) {
                          return Container(
                            color: AppColors.cream,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.videocam_off_rounded,
                                  size: 40,
                                  color: AppColors.burgundy,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Camera unavailable',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Use Demo Table 5 below or select a table manually.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      // Restrained Gold Viewfinder Frame
                      Center(
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(
                              color: AppColors.goldLight,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Quick Demo Table 5 Action
              ScanServeButton(
                label: 'Enter Demo Table 5',
                icon: Icons.table_restaurant_rounded,
                onPressed: () => _selectTable(5),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Manual Table Picker
              OutlinedButton.icon(
                onPressed: () => _showManualTablePicker(context),
                icon: const Icon(Icons.dialpad_rounded, size: 18),
                label: const Text('Select Another Table'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showManualTablePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Table',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: List.generate(8, (index) {
                  final tableNum = index + 1;
                  return ChoiceChip(
                    label: Text('Table $tableNum'),
                    selected: tableNum == 5,
                    selectedColor: AppColors.burgundyTint,
                    onSelected: (_) {
                      Navigator.pop(ctx);
                      _selectTable(tableNum);
                    },
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
  }
}
