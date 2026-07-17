import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/medicine.dart';
import '../../repositories/data_repository.dart';

class MedicineDetailScreen extends StatelessWidget {
  final Medicine medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final batches =
        repo.data.batches.where((b) => b.medicineId == medicine.id).toList();
    final transactions = repo.data.transactions
        .where((t) => t.medicineId == medicine.id)
        .toList();

    // Sort transactions by date descending
    transactions.sort((a, b) => b.date.compareTo(a.date));

    final totalStock = repo.getAvailableStock(medicine.id);
    final isLowStock = totalStock <= medicine.minStockLevel;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(medicine.name),
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Batches Stock'),
              Tab(text: 'Transaction History'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Medicine Info Card
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              medicine.name,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGreen),
                            ),
                            Text(
                              'Company: ${medicine.company}',
                              style: const TextStyle(
                                  fontSize: 14, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$totalStock ${medicine.unit}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isLowStock
                                    ? AppTheme.danger
                                    : AppTheme.primaryGreen,
                              ),
                            ),
                            Text(
                              isLowStock ? 'Low Stock Warning!' : 'Stock OK',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isLowStock
                                    ? AppTheme.danger
                                    : AppTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('Category: ${medicine.category}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        'Min Stock Alert Level: ${medicine.minStockLevel} ${medicine.unit}'),
                    if (medicine.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Description: ${medicine.description}',
                        style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: AppTheme.textSecondary),
                      ),
                    ]
                  ],
                ),
              ),
            ),

            // Tab Bar View content
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Batches
                  batches.isEmpty
                      ? const Center(
                          child: Text('No active batches for this medicine.'))
                      : ListView.builder(
                          itemCount: batches.length,
                          itemBuilder: (context, index) {
                            final b = batches[index];
                            final isExpired =
                                b.expiryDate.isBefore(DateTime.now());

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              child: ListTile(
                                leading: Icon(
                                  Icons.qr_code,
                                  color: isExpired
                                      ? AppTheme.danger
                                      : (b.currentQuantity == 0
                                          ? Colors.grey
                                          : AppTheme.primaryGreen),
                                  size: 32,
                                ),
                                title: Text('Batch: ${b.batchNumber}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        'Mfg: ${b.mfgDate.day}/${b.mfgDate.month}/${b.mfgDate.year} | Exp: ${b.expiryDate.day}/${b.expiryDate.month}/${b.expiryDate.year}'),
                                    Text(
                                        'Buy: ৳ ${b.buyingPrice} | Sell: ৳ ${b.sellingPrice}'),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${b.currentQuantity} / ${b.initialQuantity} pcs',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14),
                                    ),
                                    if (isExpired)
                                      const Text('Expired',
                                          style: TextStyle(
                                              color: AppTheme.danger,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11))
                                    else if (b.currentQuantity == 0)
                                      const Text('Out of Stock',
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                  // Tab 2: Transaction History
                  transactions.isEmpty
                      ? const Center(
                          child: Text('No transaction logs recorded.'))
                      : ListView.builder(
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            final tx = transactions[index];
                            final isStockIn = tx.type == 'IN';

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isStockIn
                                      ? AppTheme.primaryGreen.withOpacity(0.1)
                                      : AppTheme.danger.withOpacity(0.1),
                                  child: Icon(
                                    isStockIn ? Icons.add : Icons.remove,
                                    color: isStockIn
                                        ? AppTheme.primaryGreen
                                        : AppTheme.danger,
                                  ),
                                ),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isStockIn
                                          ? 'Stock In (Purchase)'
                                          : 'Stock Out (Sale)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isStockIn
                                            ? AppTheme.primaryGreen
                                            : AppTheme.danger,
                                      ),
                                    ),
                                    Text(
                                      '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        'Batch: ${tx.batchNumber} | Quantity: ${tx.quantity}'),
                                    Text(isStockIn
                                        ? 'Supplier: ${tx.partnerName}'
                                        : 'Customer: ${tx.partnerName}'),
                                    Text(
                                        'Price: ৳ ${tx.price} | Total: ৳ ${(tx.price * tx.quantity).toStringAsFixed(2)}'),
                                    if (!isStockIn)
                                      Text(
                                          'Profit: ৳ ${tx.profit.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                              color: AppTheme.primaryGreen,
                                              fontWeight: FontWeight.bold)),
                                    if (tx.note.isNotEmpty)
                                      Text('Note: ${tx.note}',
                                          style: const TextStyle(
                                              fontStyle: FontStyle.italic)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
