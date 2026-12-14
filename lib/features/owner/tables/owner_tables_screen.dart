import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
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
    final cafeId = ref.watch(activeCafeIdProvider);
    final cafeName = ref.watch(cafeConfigProvider).value?.name ?? 'Maison Roast';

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

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: ScanServeButton(
                  label: 'Download / Print All Table QRs (PDF)',
                  icon: Icons.print_rounded,
                  isOutlined: true,
                  width: double.infinity,
                  onPressed: () => _printAllQrs(cafeId, cafeName, tables),
                ),
              ),
              Expanded(
                child: GridView.builder(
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
                    final qrData = 'scanserve://cafe/$cafeId/table/${table.tableNumber}';
                    return GestureDetector(
                      onTap: () => _showQrPreview(context, table, qrData, cafeName),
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
                              data: qrData,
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
                ),
              ),
            ],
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

  pw.Page _buildQrPdfPage(String cafeName, TableModel table, String qrData) {
    const burgundy = PdfColor.fromInt(0xFF5C1624);
    const ivory = PdfColor.fromInt(0xFFFAF6F0);
    const gold = PdfColor.fromInt(0xFFC59B43);
    const textPrimary = PdfColor.fromInt(0xFF231815);
    const textMuted = PdfColor.fromInt(0xFF635652);

    return pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(24),
      build: (pwCtx) => pw.Container(
        decoration: pw.BoxDecoration(
          color: ivory,
          borderRadius: pw.BorderRadius.circular(18),
          border: pw.Border.all(color: gold, width: 2),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              decoration: const pw.BoxDecoration(
                color: burgundy,
                borderRadius: pw.BorderRadius.vertical(
                  top: pw.Radius.circular(16),
                ),
              ),
              child: pw.Column(
                children: [
                  pw.Text(
                    'SCANSERVE',
                    style: pw.TextStyle(
                      color: gold,
                      fontSize: 10,
                      letterSpacing: 3,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    cafeName,
                    style: pw.TextStyle(
                      color: ivory,
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.Expanded(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    decoration: pw.BoxDecoration(
                      color: burgundy,
                      borderRadius: pw.BorderRadius.circular(20),
                    ),
                    child: pw.Text(
                      table.label.toUpperCase(),
                      style: pw.TextStyle(
                        color: ivory,
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 18),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(14),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(14),
                      border: pw.Border.all(color: gold, width: 1.5),
                    ),
                    child: pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: qrData,
                      width: 190,
                      height: 190,
                      color: textPrimary,
                    ),
                  ),
                  pw.SizedBox(height: 18),
                  pw.Text(
                    'Scan to view menu & order',
                    style: pw.TextStyle(
                      color: textPrimary,
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Powered by ScanServe',
                    style: const pw.TextStyle(
                      color: textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printAllQrs(
    String cafeId,
    String cafeName,
    List<TableModel> tables,
  ) async {
    final doc = pw.Document();
    for (final table in tables) {
      final qrData = 'scanserve://cafe/$cafeId/table/${table.tableNumber}';
      doc.addPage(_buildQrPdfPage(cafeName, table, qrData));
    }
    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }

  void _showQrPreview(
    BuildContext context,
    TableModel table,
    String qrData,
    String cafeName,
  ) {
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
              qrData,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            QrImageView(
              data: qrData,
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
                doc.addPage(_buildQrPdfPage(cafeName, table, qrData));
                await Printing.layoutPdf(onLayout: (_) async => doc.save());
              },
            ),
          ],
        ),
      ),
    );
  }
}
