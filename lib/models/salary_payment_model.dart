class SalaryPaymentModel {
  int? id;
  int staffId;
  double amount;
  String month; // YYYY-MM
  String paymentDate;
  String? notes;
  String createdAt;

  SalaryPaymentModel({
    this.id,
    required this.staffId,
    required this.amount,
    required this.month,
    required this.paymentDate,
    this.notes,
    required this.createdAt,
  });

  factory SalaryPaymentModel.fromMap(Map<String, dynamic> map) {
    return SalaryPaymentModel(
      id: map['id'],
      staffId: map['staff_id'],
      amount: map['amount'],
      month: map['month'],
      paymentDate: map['payment_date'],
      notes: map['notes'],
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staff_id': staffId,
      'amount': amount,
      'month': month,
      'payment_date': paymentDate,
      'notes': notes,
      'created_at': createdAt,
    };
  }
}