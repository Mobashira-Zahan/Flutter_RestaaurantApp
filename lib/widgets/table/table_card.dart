// lib/widgets/table/table_card.dart

import 'package:flutter/material.dart';
import 'package:restaurant/models/table_model.dart';
import 'package:restaurant/core/enums/table_status.dart';
import 'package:restaurant/core/design/app_colors.dart';
import 'package:restaurant/core/utils/formatters.dart';

class TableCard extends StatelessWidget {
  final TableModel table;
  final VoidCallback? onTap;
  final List<Widget>? actions; // optional buttons (e.g., edit, delete, change status)

  const TableCard({
    Key? key,
    required this.table,
    this.onTap,
    this.actions,
  }) : super(key: key);

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.available:
        return AppColors.success;
      case TableStatus.occupied:
        return AppColors.error;
      case TableStatus.reserved:
        return AppColors.warning;
      default:
        return Colors.grey;
    }
  }

  String _getStatusIcon(TableStatus status) {
    switch (status) {
      case TableStatus.available:
        return '✓'; // or Icons.check
      case TableStatus.occupied:
        return '✗'; // or Icons.close
      case TableStatus.reserved:
        return '⏳'; // or Icons.hourglass_empty
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = table.statusEnum;
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: table number and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Table ${table.tableNumber}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getStatusIcon(status),
                          style: TextStyle(
                            fontSize: 14,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          status.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Capacity and location
              Row(
                children: [
                  Icon(Icons.people, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Capacity: ${table.capacity}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      table.location ?? 'No location',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              // Actions if provided
              if (actions != null && actions!.isNotEmpty) ...[
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}