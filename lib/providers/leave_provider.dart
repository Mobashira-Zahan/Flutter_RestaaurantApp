import 'package:flutter/material.dart';
import 'package:restaurant/data/repositories/leave_repo.dart';
import 'package:restaurant/models/leave_request_model.dart';

class LeaveProvider extends ChangeNotifier {
  final LeaveRepo _leaveRepo = LeaveRepo();
  List<LeaveRequestModel> _requests = [];
  bool _isLoading = false;
  String? _error;

  List<LeaveRequestModel> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRequestsForStaff(int staffId) async {
    _setLoading(true);
    try {
      _requests = await _leaveRepo.getRequestsByStaff(staffId);
    } catch (e) {
      _error = 'Failed to load leave requests: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllRequests() async {
    _setLoading(true);
    try {
      _requests = await _leaveRepo.getAllRequests();
    } catch (e) {
      _error = 'Failed to load leave requests: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<int> createRequest(LeaveRequestModel request) async {
    _setLoading(true);
    _error = null;
    try {
      final id = await _leaveRepo.createRequest(request);
      if (id > 0) {
        request.id = id;
        _requests.add(request);
      }
      return id;
    } catch (e) {
      _error = 'Failed to create leave request: $e';
      return -1;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateRequestStatus(int requestId, String status) async {
    try {
      await _leaveRepo.updateRequestStatus(requestId, status);
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index].status = status;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update request status: $e';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}