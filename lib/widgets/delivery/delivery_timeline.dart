// lib/widgets/delivery/delivery_timeline.dart

import 'package:flutter/material.dart';
import 'package:restaurant/core/enums/delivery_status.dart';
import 'package:restaurant/core/design/app_colors.dart';

class DeliveryTimeline extends StatelessWidget {
  final DeliveryStatus status;

  const DeliveryTimeline({Key? key, required this.status}) : super(key: key);

  // Define the steps in order
  static const List<DeliveryStatus> _steps = [
    DeliveryStatus.pending,
    DeliveryStatus.assigned,
    DeliveryStatus.pickedUp,
    DeliveryStatus.delivered,
  ];

  // Get status index
  int get _currentIndex {
    return _steps.indexOf(status);
  }

  // Determine color for each step
  Color _getColor(int stepIndex) {
    if (stepIndex < _currentIndex) {
      return AppColors.success; // completed
    } else if (stepIndex == _currentIndex) {
      return AppColors.primary; // current
    } else {
      return Colors.grey.shade300; // future
    }
  }

  // Get icon for each step
  IconData _getIcon(int stepIndex) {
    switch (_steps[stepIndex]) {
      case DeliveryStatus.pending:
        return Icons.hourglass_empty;
      case DeliveryStatus.assigned:
        return Icons.person;
      case DeliveryStatus.pickedUp:
        return Icons.takeout_dining;
      case DeliveryStatus.delivered:
        return Icons.check_circle;
    }
  }

  // Get label for each step
  String _getLabel(int stepIndex) {
    switch (_steps[stepIndex]) {
      case DeliveryStatus.pending:
        return 'Pending';
      case DeliveryStatus.assigned:
        return 'Assigned';
      case DeliveryStatus.pickedUp:
        return 'Picked Up';
      case DeliveryStatus.delivered:
        return 'Delivered';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(_steps.length, (index) {
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with circle background
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getColor(index).withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: _getColor(index), width: 2),
                ),
                child: Icon(
                  _getIcon(index),
                  color: _getColor(index),
                  size: 20,
                ),
              ),
              const SizedBox(height: 4),
              // Label
              Text(
                _getLabel(index),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: index <= _currentIndex ? FontWeight.bold : FontWeight.normal,
                  color: index <= _currentIndex ? _getColor(index) : Colors.grey,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}