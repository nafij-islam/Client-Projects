import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/medicine.dart';
import '../../repositories/data_repository.dart';
import 'medicine_detail_screen.dart';

class CurrentStockScreen extends StatefulWidget {
  const CurrentStockScreen({super.key});

  @override
  State<CurrentStockScreen> createState() => _CurrentStockScreenState();
}

class _CurrentStockScreenState extends State<CurrentStockScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  bool _filterLowStock = false;
  String _sortBy = 'NAME_ASC'; // NAME_ASC, STOCK_ASC, STOCK_DESC, EXPIRY_ASC

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final medicines = repo.data.medicines;
    final batches = repo.data.batches;
    final categories = repo.data.categories;

    // Filter medicines
    List<Medicine> filteredList = medicines.where((med) {
      // 1. Search Query filter (name, company, category, or associated batch numbers)
      final query = _searchQuery.toLowerCase().trim();
      final matchText = med.name.toLowerCase().contains(query) ||
          med.company.toLowerCase().contains(query) ||
          med.category.toLowerCase().contains(query);

      // Check if any associated batch matches the query
      final medBatches = batches.where((b) => b.medicineId == med.id);
      final matchBatch =
          medBatches.any((b) => b.batchNumber.toLowerCase().contains(query));

      if (query.isNotEmpty && !matchText && !matchBatch) return false;

      // 2. Category filter
      if (_selectedCategory != null && med.category != _selectedCategory)
        return false;

      // 3. Low stock filter
      final stock = repo.getAvailableStock(med.id);
      if (_filterLowStock && stock > med.minStockLevel) return false;

      return true;
    }).toList();

    // Sort medicines
    filteredList.sort((a, b) {
      final stockA = repo.getAvailableStock(a.id);
      final stockB = repo.getAvailableStock(b.id);

      switch (_sortBy) {
        case 'NAME_ASC':
          return a.name.compareTo(b.name);
        case 'STOCK_ASC':
          return stockA.compareTo(stockB);
        case 'STOCK_DESC':
          return stockB.compareTo(stockA);
        case 'EXPIRY_ASC':
          // Find nearest expiry for A
          final batchesA = batches
              .where((bt) => bt.medicineId == a.id && bt.currentQuantity > 0)
              .toList();
          final batchesB = batches
              .where((bt) => bt.medicineId == b.id && bt.currentQuantity > 0)
              .toList();

          if (batchesA.isEmpty && batchesB.isEmpty) return 0;
          if (batchesA.isEmpty) return 1;
          if (batchesB.isEmpty) return -1;

          batchesA.sort((x, y) => x.expiryDate.compareTo(y.expiryDate));
          batchesB.sort((x, y) => x.expiryDate.compareTo(y.expiryDate));

          return batchesA.first.expiryDate.compareTo(batchesB.first.expiryDate);
        default:
          return a.name.compareTo(b.name);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Stock Inventory'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter Bar Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search by medicine, company, batch...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                          ),
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Filter selectors
                  Row(
                    children: [
                      // Category Filter
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category Filter',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          items: [
                            const DropdownMenuItem(
                                value: null, child: Text('All Categories')),
                            ...categories.map((c) =>
                                DropdownMenuItem(value: c, child: Text(c))),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedCategory = val;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Sort Filter
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _sortBy,
                          decoration: const InputDecoration(
                            labelText: 'Sort By',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'NAME_ASC', child: Text('Name (A-Z)')),
                            DropdownMenuItem(
                                value: 'STOCK_ASC',
                                child: Text('Stock (Low to High)')),
                            DropdownMenuItem(
                                value: 'STOCK_DESC',
                                child: Text('Stock (High to Low)')),
                            DropdownMenuItem(
                                value: 'EXPIRY_ASC',
                                child: Text('Nearest Expiry First')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _sortBy = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Low Stock Toggle Button
                  Row(
                    children: [
                      FilterChip(
                        label: const Text('Show Low Stock Items Only'),
                        selected: _filterLowStock,
                        selectedColor: AppTheme.danger.withOpacity(0.2),
                        checkmarkColor: AppTheme.danger,
                        labelStyle: TextStyle(
                          color: _filterLowStock
                              ? AppTheme.danger
                              : AppTheme.textPrimary,
                          fontWeight: _filterLowStock
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          setState(() {
                            _filterLowStock = val;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // List results
          Expanded(
            child: filteredList.isEmpty
                ? const Center(
                    child: Text('No stock items match your filter criteria.'))
                : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final med = filteredList[index];
                      final availableStock = repo.getAvailableStock(med.id);
                      final medBatches =
                          batches.where((b) => b.medicineId == med.id).toList();
                      final isLowStock = availableStock <= med.minStockLevel;

                      // Find nearest expiry date
                      DateTime? nearestExpiry;
                      final nonZeroBatches = medBatches
                          .where((b) => b.currentQuantity > 0)
                          .toList();
                      if (nonZeroBatches.isNotEmpty) {
                        nonZeroBatches.sort(
                            (x, y) => x.expiryDate.compareTo(y.expiryDate));
                        nearestExpiry = nonZeroBatches.first.expiryDate;
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MedicineDetailScreen(medicine: med),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Left icon and Category
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: isLowStock
                                      ? AppTheme.danger.withOpacity(0.1)
                                      : AppTheme.primaryGreen.withOpacity(0.1),
                                  child: Icon(
                                    Icons.medication,
                                    color: isLowStock
                                        ? AppTheme.danger
                                        : AppTheme.primaryGreen,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // Center Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        med.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppTheme.textPrimary),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${med.company} | ${med.category}',
                                        style: const TextStyle(
                                            color: AppTheme.textSecondary,
                                            fontSize: 12),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Batches count: ${medBatches.length}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blueGrey),
                                      ),
                                      if (nearestExpiry != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'Nearest Exp: ${nearestExpiry.day}/${nearestExpiry.month}/${nearestExpiry.year}',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.purple,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ]
                                    ],
                                  ),
                                ),

                                // Right Quantity
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$availableStock ${med.unit}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: isLowStock
                                            ? AppTheme.danger
                                            : AppTheme.primaryGreen,
                                      ),
                                    ),
                                    if (isLowStock) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color:
                                              AppTheme.danger.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Low Stock',
                                          style: TextStyle(
                                              color: AppTheme.danger,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ]
                                  ],
                                ),
                              ],
                            ),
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
}
