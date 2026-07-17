import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/transaction.dart';
import '../../models/medicine.dart';
import '../../repositories/data_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _dateFilter = 'THIS_MONTH'; // TODAY, THIS_WEEK, THIS_MONTH, CUSTOM
  DateTimeRange? _customDateRange;

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _customDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 7)),
            end: DateTime.now(),
          ),
    );

    if (picked != null) {
      setState(() {
        _dateFilter = 'CUSTOM';
        _customDateRange = picked;
      });
    }
  }

  // Filter transactions based on date filter selection
  List<StockTransaction> _getFilteredTransactions(
      List<StockTransaction> allTxs) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime start;
    DateTime end = now;

    switch (_dateFilter) {
      case 'TODAY':
        start = today;
        break;
      case 'THIS_WEEK':
        start = today.subtract(
            Duration(days: today.weekday - 1)); // Start of week (Monday)
        break;
      case 'THIS_MONTH':
        start = DateTime(today.year, today.month, 1); // Start of month
        break;
      case 'CUSTOM':
        if (_customDateRange != null) {
          start = DateTime(_customDateRange!.start.year,
              _customDateRange!.start.month, _customDateRange!.start.day);
          end = DateTime(
              _customDateRange!.end.year,
              _customDateRange!.end.month,
              _customDateRange!.end.day,
              23,
              59,
              59);
        } else {
          start = DateTime(today.year, today.month, 1);
        }
        break;
      default:
        start = DateTime(today.year, today.month, 1);
    }

    return allTxs
        .where((tx) =>
            tx.date.isAfter(start.subtract(const Duration(milliseconds: 1))) &&
            tx.date.isBefore(end.add(const Duration(milliseconds: 1))))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final allTxs = repo.data.transactions;
    final batches = repo.data.batches;
    final medicines = repo.data.medicines;
    final currency = repo.data.settings.currencySymbol;
    final alertDays = repo.data.settings.expiryAlertDays;

    final filteredTxs = _getFilteredTransactions(allTxs);

    // 1. Calculations for dynamic dashboard summary cards
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    // Today's Sales
    final todaySales = allTxs
        .where((t) =>
            t.type == 'OUT' &&
            t.date
                .isAfter(todayStart.subtract(const Duration(milliseconds: 1))))
        .fold(0.0, (sum, t) => sum + (t.price * t.quantity));

    // Monthly Sales
    final monthlySales = allTxs
        .where((t) =>
            t.type == 'OUT' &&
            t.date
                .isAfter(monthStart.subtract(const Duration(milliseconds: 1))))
        .fold(0.0, (sum, t) => sum + (t.price * t.quantity));

    // Profit/Loss for filtered period
    final filteredProfit = filteredTxs
        .where((t) => t.type == 'OUT')
        .fold(0.0, (sum, t) => sum + t.profit);

    // Stock Value (Total current inventory valued at buying prices)
    final stockValue = batches.fold(
        0.0, (sum, b) => sum + (b.currentQuantity * b.buyingPrice));

    // Expiring Soon (Count of batches expiring within settings limit and current stock > 0)
    final expiringSoonCount = batches
        .where((b) =>
            b.currentQuantity > 0 &&
            b.expiryDate.difference(now).inDays <= alertDays)
        .length;

    // Low Stock Items (Count of medicines below min stock level)
    int lowStockCount = 0;
    for (var m in medicines) {
      final stock = repo.getAvailableStock(m.id);
      if (stock <= m.minStockLevel) {
        lowStockCount++;
      }
    }

    // 2. Compute Top Selling Medicines
    final salesMap = <String, int>{}; // medicineId -> quantity
    for (var tx in filteredTxs.where((t) => t.type == 'OUT')) {
      salesMap[tx.medicineId] = (salesMap[tx.medicineId] ?? 0) + tx.quantity;
    }
    final topSellingIds = salesMap.keys.toList()
      ..sort((a, b) => salesMap[b]!.compareTo(salesMap[a]!));

    // 3. Compute recent transactions lists
    final recentIn = filteredTxs.where((t) => t.type == 'IN').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentOut = filteredTxs.where((t) => t.type == 'OUT').toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;
    final isTablet = size.width >= 600 && size.width <= 1024;
    final gridCount = isDesktop ? 6 : (isTablet ? 3 : 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Statistics'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Filter Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Report Filter Period:',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Today'),
                      selected: _dateFilter == 'TODAY',
                      onSelected: (val) {
                        if (val) setState(() => _dateFilter = 'TODAY');
                      },
                    ),
                    ChoiceChip(
                      label: const Text('This Week'),
                      selected: _dateFilter == 'THIS_WEEK',
                      onSelected: (val) {
                        if (val) setState(() => _dateFilter = 'THIS_WEEK');
                      },
                    ),
                    ChoiceChip(
                      label: const Text('This Month'),
                      selected: _dateFilter == 'THIS_MONTH',
                      onSelected: (val) {
                        if (val) setState(() => _dateFilter = 'THIS_MONTH');
                      },
                    ),
                    ChoiceChip(
                      label: Text(_dateFilter == 'CUSTOM' &&
                              _customDateRange != null
                          ? '${_customDateRange!.start.day}/${_customDateRange!.start.month} - ${_customDateRange!.end.day}/${_customDateRange!.end.month}'
                          : 'Custom Range'),
                      selected: _dateFilter == 'CUSTOM',
                      onSelected: (val) {
                        _selectCustomDateRange();
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Metrics Summary Grid
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: isDesktop ? 1.4 : 1.2,
              ),
              children: [
                _buildReportCard(
                    "Today's Sales",
                    '$currency ${todaySales.toStringAsFixed(0)}',
                    Icons.shopping_bag_outlined,
                    Colors.blue),
                _buildReportCard(
                    "Monthly Sales",
                    '$currency ${monthlySales.toStringAsFixed(0)}',
                    Icons.calendar_today_outlined,
                    Colors.indigo),
                _buildReportCard(
                    "Period Profit/Loss",
                    '$currency ${filteredProfit.toStringAsFixed(0)}',
                    Icons.trending_up,
                    Colors.orange),
                _buildReportCard(
                    "Stock Value",
                    '$currency ${stockValue.toStringAsFixed(0)}',
                    Icons.account_balance_wallet_outlined,
                    Colors.teal),
                _buildReportCard("Expiring Soon", '$expiringSoonCount Items',
                    Icons.warning_amber_outlined, Colors.amber),
                _buildReportCard("Low Stock Items", '$lowStockCount Items',
                    Icons.trending_down, Colors.red),
              ],
            ),
            const SizedBox(height: 32),

            // Top Sellers and Expiring Lists Row (Split for wide layouts)
            isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildTopSellingSection(
                            topSellingIds, salesMap, medicines),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _buildRecentHistorySection(recentIn, recentOut),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildTopSellingSection(
                          topSellingIds, salesMap, medicines),
                      const SizedBox(height: 24),
                      _buildRecentHistorySection(recentIn, recentOut),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                Text(
                  title.split(' ').first,
                  style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary),
                ),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopSellingSection(List<String> topSellingIds,
      Map<String, int> salesMap, List<Medicine> medicines) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top-Selling Medicines (Period)',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen),
            ),
            const Divider(height: 20),
            topSellingIds.isEmpty
                ? const SizedBox(
                    height: 150,
                    child: Center(
                        child: Text('No sales recorded for this period.')),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount:
                        topSellingIds.length > 5 ? 5 : topSellingIds.length,
                    itemBuilder: (context, index) {
                      final medId = topSellingIds[index];
                      final med = medicines.firstWhere((m) => m.id == medId,
                          orElse: () => Medicine(
                              id: '',
                              name: 'Deleted Medicine',
                              category: '',
                              company: '',
                              unit: '',
                              minStockLevel: 0));
                      final qty = salesMap[medId]!;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryGreen.withOpacity(0.1),
                          child: Text('${index + 1}',
                              style: const TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.bold)),
                        ),
                        title: Text(med.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(med.company),
                        trailing: Text(
                          '$qty ${med.unit} sold',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHistorySection(
      List<StockTransaction> recentIn, List<StockTransaction> recentOut) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: DefaultTabController(
          length: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent Logged Activities',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen),
              ),
              const SizedBox(height: 8),
              const TabBar(
                labelColor: AppTheme.primaryGreen,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorColor: AppTheme.primaryGreen,
                tabs: [
                  Tab(text: 'Purchases (In)'),
                  Tab(text: 'Sales (Out)'),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: TabBarView(
                  children: [
                    // Purchases In
                    recentIn.isEmpty
                        ? const Center(
                            child: Text('No stock-in for this period.'))
                        : ListView.builder(
                            itemCount:
                                recentIn.length > 5 ? 5 : recentIn.length,
                            itemBuilder: (context, idx) {
                              final tx = recentIn[idx];
                              return ListTile(
                                dense: true,
                                title: Text(tx.medicineName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                    'Supplier: ${tx.partnerName} | Qty: ${tx.quantity}'),
                                trailing: Text(
                                  '${tx.date.day}/${tx.date.month}',
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary),
                                ),
                              );
                            },
                          ),

                    // Sales Out
                    recentOut.isEmpty
                        ? const Center(child: Text('No sales for this period.'))
                        : ListView.builder(
                            itemCount:
                                recentOut.length > 5 ? 5 : recentOut.length,
                            itemBuilder: (context, idx) {
                              final tx = recentOut[idx];
                              return ListTile(
                                dense: true,
                                title: Text(tx.medicineName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                    'Customer: ${tx.partnerName} | Qty: ${tx.quantity}'),
                                trailing: Text(
                                  '${tx.date.day}/${tx.date.month}',
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary),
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
      ),
    );
  }
}
