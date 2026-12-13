import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../core/widgets/scanserve_error_state.dart';
import '../../../core/widgets/scanserve_shimmer.dart';
import '../../../models/table_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/firebase_providers.dart';

class OwnerTablesScreen extends ConsumerWidget {
  const OwnerTablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(tablesProvider);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.burgundy,
        foregroundColor: AppColors.ivory,
        onPressed: () => _addTable(context, ref, tablesAsync.value ?? []),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Table'),
      ),
      body: tablesAsync.when(
        loading: () => ListView.separated(
          padding: AppSpacing.screenPadding,
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) => const ScanServeShimmer(height: 80),
        ),
        error: (err, _) => ScanServeErrorState(
          message: err.toString(),
          onRetry: () => ref.invalidate(tablesProvider),
        ),
        data: (tables) {
          if (tables.isEmpty) {
            return const ScanServeEmptyState(
              icon: Icons.table_restaurant_outlined,
              title: 'No tables configured',
              subtitle: 'Add tables to generate scannable QR codes.',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              88,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.95,
            ),
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];
              return GestureDetector(
                onTap: () => _showQrPreview(context, table),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      QrImageView(
                        data: table.qrData,
                        version: QrVersions.auto,
                        size: 86,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        table.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Seats ${table.capacity}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addTable(
    BuildContext context,
    WidgetRef ref,
    List<TableModel> existing,
  ) async {
    final nextNum = existing.isEmpty
        ? 1
        : existing.map((e) => e.tableNumber).reduce((a, b) => a > b ? a : b) + 1;
    final table = TableModel(
      id: 'table_$nextNum',
      tableNumber: nextNum,
      label: 'Table $nextNum',
      capacity: 4,
    );
    await ref.read(firebaseServiceProvider).saveTable(table);
  }

  void _showQrPreview(BuildContext context, TableModel table) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              table.label,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              table.qrData,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            QrImageView(
              data: table.qrData,
              version: QrVersions.auto,
              size: 200,
            ),
            const SizedBox(height: AppSpacing.lg),
            ScanServeButton(
              label: 'Export / Print QR PDF',
              icon: Icons.picture_as_pdf_rounded,
              width: double.infinity,
              onPressed: () async {
                final doc = pw.Document();
                doc.addPage(
                  pw.Page(
                    build: (pwCtx) => pw.Center(
                      child: pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text(
                            'ScanServe • ${table.label}',
                            style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 20),
                          pw.BarcodeWidget(
                            barcode: pw.Barcode.qrCode(),
                            data: table.qrData,
                            width: 220,
                            height: 220,
                          ),
                          pw.SizedBox(height: 16),
                          pw.Text('Scan to view menu & order'),
                        ],
                      ),
                    ),
                  ),
                );
                await Printing.layoutPdf(onLayout: (_) async => doc.save());
              },
            ),
          ],
        ),
      ),
    );
  }
}
