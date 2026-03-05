// lib/services/print_service.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:restaurant/models/order_model.dart';
import 'package:restaurant/models/order_item_model.dart';
import 'package:restaurant/core/constants/app_constants.dart';
import 'package:restaurant/core/utils/formatters.dart';
import 'package:path_provider/path_provider.dart';

class PrintService {
  /// Mock print invoice – generates a PDF and sends to printer or saves
  static Future<void> printInvoice(
    OrderModel order,
    List<OrderItemModel> items,
  ) async {
    try {
      // Generate PDF
      final pdf = await _generateInvoicePdf(order, items);

      // Print or save
      await Printing.layoutPdf(
        onLayout: (format) async => pdf,
        name: 'Invoice_${order.orderNumber}.pdf',
      );

      debugPrint('Invoice printed: ${order.orderNumber}');
    } catch (e) {
      debugPrint('Print error: $e');
      // In a real app, you might show a snackbar or handle error gracefully
    }
  }

  /// Generate invoice PDF
  static Future<Uint8List> _generateInvoicePdf(
    OrderModel order,
    List<OrderItemModel> items,
  ) async {
    final pdf = pw.Document();

    // Load a font if needed (optional)
    // final font = await PdfGoogleFonts.nunitoRegular();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      AppConstants.appName,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Invoice'),
                  ],
                ),
                pw.Text(
                  'Date: ${Formatters.formatDate(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Bill To:',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text('Customer ID: ${order.userId}'),
                  // In a real app, fetch customer name
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Invoice #: INV-${order.orderNumber}'),
                  pw.Text('Order #: ${order.orderNumber}'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['Item', 'Quantity', 'Price', 'Total'],
            data: items.map((item) {
              return [
                item.menuItemId.toString(), // ideally fetch item name
                item.quantity.toString(),
                Formatters.formatCurrency(item.pricePerUnit),
                Formatters.formatCurrency(item.totalPrice),
              ];
            }).toList(),
            border: pw.TableBorder.all(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Subtotal: ${Formatters.formatCurrency(order.totalAmount)}',
                  ),
                  pw.Text('Tax: ${Formatters.formatCurrency(order.taxAmount)}'),
                  if (order.deliveryCharge != null && order.deliveryCharge! > 0)
                    pw.Text(
                      'Delivery: ${Formatters.formatCurrency(order.deliveryCharge!)}',
                    ),
                  if (order.discountAmount > 0)
                    pw.Text(
                      'Discount: ${Formatters.formatCurrency(order.discountAmount)}',
                    ),
                  pw.Divider(),
                  pw.Text(
                    'Total: ${Formatters.formatCurrency(order.grandTotal)}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 40),
          pw.Center(child: pw.Text('Thank you for your order!')),
        ],
      ),
    );

    return pdf.save();
  }

  /// Save PDF to device (optional)
  static Future<File> savePdfToDevice(
    Uint8List pdfBytes,
    String fileName,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    return file;
  }
}
