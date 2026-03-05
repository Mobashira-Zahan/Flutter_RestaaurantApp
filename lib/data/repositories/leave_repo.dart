
import 'package:restaurant/data/local/database_helper.dart';
import 'package:restaurant/models/leave_request_model.dart';
import 'package:restaurant/core/constants/table_names.dart';

class LeaveRepo {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> createRequest(LeaveRequestModel request) async {
    return await _dbHelper.insert('leave_requests', request.toMap());
  }

  Future<List<LeaveRequestModel>> getRequestsByStaff(int staffId) async {
    final maps = await _dbHelper.query(
      'leave_requests',
      where: 'staff_id = ?',
      whereArgs: [staffId],
      orderBy: 'applied_at DESC',
    );
    return maps.map((map) => LeaveRequestModel.fromMap(map)).toList();
  }

  Future<List<LeaveRequestModel>> getAllRequests() async {
    final maps = await _dbHelper.queryAll('leave_requests');
    return maps.map((map) => LeaveRequestModel.fromMap(map)).toList();
  }

  Future<int> updateRequestStatus(int requestId, String status) async {
    return await _dbHelper.update(
      'leave_requests',
      {'status': status, 'reviewed_at': DateTime.now().toIso8601String()},
      'id = ?',
      [requestId],
    );
  }
}