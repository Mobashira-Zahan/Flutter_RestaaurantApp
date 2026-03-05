class InvoiceModel {
  int? id;
  int orderId;
  String invoiceNumber;
  String invoiceDate;
  String? pdfPath;
  String createdAt;

  InvoiceModel({
    this.id,
    required this.orderId,
    required this.invoiceNumber,
    required this.invoiceDate,
    this.pdfPath,
    required this.createdAt,
  });

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      id: map['id'],
      orderId: map['order_id'],
      invoiceNumber: map['invoice_number'],
      invoiceDate: map['invoice_date'],
      pdfPath: map['pdf_path'],
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'invoice_number': invoiceNumber,
      'invoice_date': invoiceDate,
      'pdf_path': pdfPath,
      'created_at': createdAt,
    };
  }
}
