import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/batch.dart';
import '../../models/medicine.dart';
import '../../repositories/data_repository.dart';

class ExpiryAlertScreen extends StatefulWidget {
  const ExpiryAlertScreen({super.key});

  @override
  State<ExpiryAlertScreen> createState() => _ExpiryAlertScreenState();
}

class _ExpiryAlertScreenState extends State<ExpiryAlertScreen> {
  bool _showZeroStock = false;

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final batches = repo.data.batches;
    final medicines = repo.data.medicines;
    final alertDays = repo.data.settings.expiryAlertDays;

    final now = DateTime.now();

    // Filter and compute remaining days
    List<_ExpiryItem> alertItems = [];
    for (var b in batches) {
      if (!_showZeroStock && b.currentQuantity <= 0) continue;

      final med = medicines.firstWhere((m) => m.id == b.medicineId,
          orElse: () => Medicine(
              id: '',
              name: 'Unknown',
              category: '',
              company: '',
              unit: '',
              minStockLevel: 0));

      if (med.id.isEmpty) continue; // Skip orphan batches

      final difference = b.expiryDate.difference(now).inDays;

      // We show items if they are expired OR within the alert period
      if (difference <= alertDays) {
        alertItems.add(_ExpiryItem(
          batch: b,
          medicineName: med.name,
          unit: med.unit,
          company: med.company,
          remainingDays: difference,
        ));
      }
    }

    // Sort: Nearest expiry first (smallest remaining days first, which can be negative)
    alertItems.sort((a, b) => a.remainingDays.compareTo(b.remainingDays));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expiry Alerts Panel'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter toggle bar
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Configured Alert Period: $alertDays Days',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textSecondary),
                ),
                Row(
                  children: [
                    const Text('Show Zero Stock Batches'),
                    Switch(
                      value: _showZeroStock,
                      activeColor: AppTheme.primaryGreen,
                      onChanged: (val) {
                        setState(() {
                          _showZeroStock = val;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Colored Legend
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildLegendItem('Expired', AppTheme.danger),
                  const SizedBox(width: 8),
                  _buildLegendItem('Within 7 Days', Colors.orange),
                  const SizedBox(width: 8),
                  _buildLegendItem('Within 15 Days', AppTheme.warning),
                  const SizedBox(width: 8),
                  _buildLegendItem(
                      'Within $alertDays Days', AppTheme.primaryGreen),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // List Items
          Expanded(
            child: alertItems.isEmpty
                ? const Center(
                    child: Text('No batches are expiring soon or expired.'))
                : ListView.builder(
                    itemCount: alertItems.length,
                    itemBuilder: (context, index) {
                      final item = alertItems[index];
                      final isExpired = item.remainingDays <= 0;

                      // Determine colors based on remaining days
                      Color statusColor;
                      String statusText;

                      if (isExpired) {
                        statusColor = AppTheme.danger;
                        statusText = 'Expired';
                      } else if (item.remainingDays <= 7) {
                        statusColor = Colors.orange;
                        statusText = 'Expiring in ${item.remainingDays} days';
                      } else if (item.remainingDays <= 15) {
                        statusColor = AppTheme.warning;
                        statusText = 'Expiring in ${item.remainingDays} days';
                      } else {
                        statusColor = AppTheme.primaryGreen;
                        statusText = 'Expiring in ${item.remainingDays} days';
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                              color: statusColor.withOpacity(0.5), width: 1.5),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Left Icon Indicator
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isExpired
                                      ? Icons.cancel_outlined
                                      : Icons.timer_outlined,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Center Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.medicineName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AppTheme.textPrimary),
                                    ),
                                    Text(
                                      'Batch: ${item.batch.batchNumber} | ${item.company}',
                                      style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Expiry: ${item.batch.expiryDate.day}/${item.batch.expiryDate.month}/${item.batch.expiryDate.year}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),

                              // Right status and qty
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${item.batch.currentQuantity} ${item.unit}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: TextStyle(
                                          color: statusColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _ExpiryItem {
  final Batch batch;
  final String medicineName;
  final String unit;
  final String company;
  final int remainingDays;

  _ExpiryItem({
    required this.batch,
    required this.medicineName,
    required this.unit,
    required this.company,
    required this.remainingDays,
  });
}
