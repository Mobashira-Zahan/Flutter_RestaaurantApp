// lib/screens/admin/reports_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/providers/report_provider.dart';
import 'package:restaurant/core/utils/formatters.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _setDefaultDates();
    Future.microtask(() {
      final reportProvider = Provider.of<ReportProvider>(
        context,
        listen: false,
      );
      reportProvider.loadSalesSummary(_startDate!, _endDate!);
      reportProvider.loadPopularItems();
    });
  }

  void _setDefaultDates() {
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    // Ensure _endDate is never after today
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    _endDate = lastDayOfMonth.isAfter(now) ? now : lastDayOfMonth;
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _startDate!,
        end: _endDate!.isAfter(DateTime.now()) ? DateTime.now() : _endDate!,
      ),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      final reportProvider = Provider.of<ReportProvider>(
        context,
        listen: false,
      );
      await reportProvider.loadSalesSummary(_startDate!, _endDate!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = Provider.of<ReportProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
          ),
        ],
      ),
      body: reportProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sales Summary',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text('From: ${Formatters.formatDate(_startDate!)}'),
                          Text('To: ${Formatters.formatDate(_endDate!)}'),
                          const Divider(),
                          if (reportProvider.salesSummary != null) ...[
                            _buildRow(
                              'Total Orders',
                              reportProvider.salesSummary!['total_orders']
                                  .toString(),
                            ),
                            _buildRow(
                              'Total Revenue',
                              Formatters.formatCurrency(
                                reportProvider.salesSummary!['total_revenue'] ??
                                    0,
                              ),
                            ),
                            _buildRow(
                              'Avg Order Value',
                              Formatters.formatCurrency(
                                reportProvider
                                        .salesSummary!['avg_order_value'] ??
                                    0,
                              ),
                            ),
                            _buildRow(
                              'Completed Orders',
                              reportProvider.salesSummary!['completed_orders']
                                  .toString(),
                            ),
                            _buildRow(
                              'Paid Revenue',
                              Formatters.formatCurrency(
                                reportProvider.salesSummary!['paid_revenue'] ??
                                    0,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Popular Items',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...reportProvider.popularItems.map((item) {
                    return Card(
                      child: ListTile(
                        leading: Text('${item['total_quantity']}x'),
                        title: Text(item['name']),
                        trailing: Text(
                          Formatters.formatCurrency(item['total_sales']),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
