import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/order_model.dart';

class BillPdfService {
  BillPdfService._();

  static Future<void> printOrDownloadBill({
    required String cafeName,
    required OrderModel order,
  }) async {
    const burgundy = PdfColor.fromInt(0xFF6B1220);
    const ivory = PdfColor.fromInt(0xFFFFF8EC);
    const gold = PdfColor.fromInt(0xFFC49A3C);
    const textPrimary = PdfColor.fromInt(0xFF2B1A12);
    const textMuted = PdfColor.fromInt(0xFF7A6A5E);

    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt);
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(20),
        build: (ctx) => pw.Container(
          decoration: pw.BoxDecoration(
            color: ivory,
            borderRadius: pw.BorderRadius.circular(14),
            border: pw.Border.all(color: gold, width: 1.5),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: const pw.BoxDecoration(
                  color: burgundy,
                  borderRadius: pw.BorderRadius.vertical(
                    top: pw.Radius.circular(12),
                  ),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      cafeName,
                      style: pw.TextStyle(
                        color: ivory,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'PAPERLESS TAX INVOICE',
                      style: pw.TextStyle(
                        color: gold,
                        fontSize: 9,
                        letterSpacing: 2,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(16),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Order ${order.orderNumber}',
                          style: pw.TextStyle(
                            color: textPrimary,
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        pw.Text(
                          'Table ${order.tableNumber}',
                          style: pw.TextStyle(
                            color: burgundy,
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Customer: ${order.customerName}  •  $dateStr',
                      style: const pw.TextStyle(color: textMuted, fontSize: 9.5),
                    ),
                    pw.Divider(color: gold, height: 18),
                    ...order.items.map(
                      (item) => pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 6),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              child: pw.Text(
                                '${item.quantity}x ${item.name}',
                                style: const pw.TextStyle(
                                  color: textPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            pw.Text(
                              'Rs. ${item.totalPrice.toStringAsFixed(0)}',
                              style: const pw.TextStyle(
                                color: textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.Divider(color: gold, height: 18),
                    _row('Subtotal', 'Rs. ${order.subtotal.toStringAsFixed(2)}',
                        textMuted),
                    pw.SizedBox(height: 4),
                    _row('GST', 'Rs. ${order.gstAmount.toStringAsFixed(2)}',
                        textMuted),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total Paid',
                          style: pw.TextStyle(
                            color: burgundy,
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Rs. ${order.totalAmount.toStringAsFixed(2)}',
                          style: pw.TextStyle(
                            color: burgundy,
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 12),
                    pw.Text(
                      'Payment: ${order.paymentMethod.name.toUpperCase()} (${order.paymentStatus.name.toUpperCase()})',
                      style: const pw.TextStyle(color: textMuted, fontSize: 9.5),
                    ),
                    if (order.transactionId != null &&
                        order.transactionId!.isNotEmpty)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 2),
                        child: pw.Text(
                          'Transaction ID: ${order.transactionId}',
                          style: const pw.TextStyle(
                              color: textMuted, fontSize: 9.5),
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

    await Printing.layoutPdf(onLayout: (_) async => doc.save());
  }

  static pw.Widget _row(String label, String value, PdfColor color) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(color: color, fontSize: 10.5)),
        pw.Text(value, style: pw.TextStyle(color: color, fontSize: 10.5)),
      ],
    );
  }
}
