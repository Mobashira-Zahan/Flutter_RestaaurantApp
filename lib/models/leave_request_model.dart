class LeaveRequestModel {
  int? id;
  int staffId;
  String startDate;
  String endDate;
  String? reason;
  String status; // pending, approved, rejected
  String appliedAt;
  String? reviewedAt;

  LeaveRequestModel({
    this.id,
    required this.staffId,
    required this.startDate,
    required this.endDate,
    this.reason,
    required this.status,
    required this.appliedAt,
    this.reviewedAt,
  });

  factory LeaveRequestModel.fromMap(Map<String, dynamic> map) {
    return LeaveRequestModel(
      id: map['id'],
      staffId: map['staff_id'],
      startDate: map['start_date'],
      endDate: map['end_date'],
      reason: map['reason'],
      status: map['status'],
      appliedAt: map['applied_at'],
      reviewedAt: map['reviewed_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staff_id': staffId,
      'start_date': startDate,
      'end_date': endDate,
      'reason': reason,
      'status': status,
      'applied_at': appliedAt,
      'reviewed_at': reviewedAt,
    };
  }
}