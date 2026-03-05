// lib/providers/invoice_provider.dart

import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/invoice_repo.dart';
import 'package:restaurant/models/invoice_model.dart';

class InvoiceProvider extends ChangeNotifier {
  final InvoiceRepo _invoiceRepo = InvoiceRepo();

  InvoiceModel? _currentInvoice;
  List<InvoiceModel> _invoices = [];
  bool _isLoading = false;
  String? _error;

  InvoiceModel? get currentInvoice => _currentInvoice;
  List<InvoiceModel> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadInvoiceForOrder(int orderId) async {
    _setLoading(true);
    try {
      _currentInvoice = await _invoiceRepo.getInvoiceByOrder(orderId);
    } catch (e) {
      _error = 'Failed to load invoice: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllInvoices() async {
    _setLoading(true);
    try {
      _invoices = await _invoiceRepo.getAllInvoices();
    } catch (e) {
      _error = 'Failed to load invoices: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<int> createInvoice(InvoiceModel invoice) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _invoiceRepo.createInvoice(invoice);
      if (id > 0) {
        invoice.id = id;
        _currentInvoice = invoice;
        _invoices.add(invoice);
      }
      return id;
    } catch (e) {
      _error = 'Failed to create invoice: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePdfPath(int invoiceId, String pdfPath) async {
    try {
      await _invoiceRepo.updateInvoicePdfPath(invoiceId, pdfPath);
      if (_currentInvoice?.id == invoiceId) {
        _currentInvoice?.pdfPath = pdfPath;
      }
      final index = _invoices.indexWhere((inv) => inv.id == invoiceId);
      if (index != -1) {
        _invoices[index].pdfPath = pdfPath;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update PDF path: $e';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
