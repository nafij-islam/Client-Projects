import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/medicine.dart';
import '../../models/batch.dart';
import '../../repositories/data_repository.dart';

class StockOutScreen extends StatefulWidget {
  const StockOutScreen({super.key});

  @override
  State<StockOutScreen> createState() => _StockOutScreenState();
}

class _StockOutScreenState extends State<StockOutScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _customerController = TextEditingController();
  final _quantityController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _transactionDate = DateTime.now();
  Medicine? _selectedMedicine;
  Batch? _selectedBatch; // null means "Auto-select using FEFO"
  int _availableQty = 0;

  @override
  void dispose() {
    _customerController.dispose();
    _quantityController.dispose();
    _sellingPriceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _transactionDate = picked;
      });
    }
  }

  void _onMedicineChanged(Medicine? med) {
    if (med == null) return;
    final repo = Provider.of<DataRepository>(context, listen: false);
    final available = repo.getAvailableStock(med.id);

    setState(() {
      _selectedMedicine = med;
      _selectedBatch = null; // Default to Auto FEFO
      _availableQty = available;
      _quantityController.clear();

      // Try to find a default selling price (from the first available batch, or zero)
      final batches = repo.data.batches
          .where((b) => b.medicineId == med.id && b.currentQuantity > 0)
          .toList();
      if (batches.isNotEmpty) {
        // Sort by expiry to match FEFO price
        batches.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
        _sellingPriceController.text = batches.first.sellingPrice.toString();
      } else {
        _sellingPriceController.clear();
      }
    });
  }

  void _onBatchChanged(dynamic val) {
    final repo = Provider.of<DataRepository>(context, listen: false);
    if (val == 'FEFO') {
      final available = repo.getAvailableStock(_selectedMedicine!.id);
      setState(() {
        _selectedBatch = null;
        _availableQty = available;

        final batches = repo.data.batches
            .where((b) =>
                b.medicineId == _selectedMedicine!.id && b.currentQuantity > 0)
            .toList();
        if (batches.isNotEmpty) {
          batches.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
          _sellingPriceController.text = batches.first.sellingPrice.toString();
        }
      });
    } else if (val is Batch) {
      setState(() {
        _selectedBatch = val;
        _availableQty = val.currentQuantity;
        _sellingPriceController.text = val.sellingPrice.toString();
      });
    }
  }

  void _saveStockOut() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMedicine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a Medicine'),
            backgroundColor: AppTheme.danger),
      );
      return;
    }

    final qty = int.parse(_quantityController.text);
    if (qty > _availableQty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error: Quantity exceeds available stock!'),
            backgroundColor: AppTheme.danger),
      );
      return;
    }

    final repo = Provider.of<DataRepository>(context, listen: false);
    final batchNo = _selectedBatch != null ? _selectedBatch!.batchNumber : '';
    final sellPrice = double.parse(_sellingPriceController.text);

    final success = repo.stockOut(
      customer: _customerController.text.trim(),
      date: _transactionDate,
      medicineId: _selectedMedicine!.id,
      batchNumber: batchNo,
      quantity: qty,
      sellingPrice: sellPrice,
      note: _noteController.text.trim(),
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Stock Out / Sale recorded successfully!'),
            backgroundColor: AppTheme.success),
      );

      // Reset
      _quantityController.clear();
      _sellingPriceController.clear();
      _noteController.clear();
      _customerController.clear();
      setState(() {
        _selectedMedicine = null;
        _selectedBatch = null;
        _availableQty = 0;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error recording stock out.'),
            backgroundColor: AppTheme.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final medicines = repo.data.medicines;
    final allBatches = repo.data.batches;

    final medicineBatches = _selectedMedicine == null
        ? <Batch>[]
        : allBatches
            .where((b) =>
                b.medicineId == _selectedMedicine!.id && b.currentQuantity > 0)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Out / Sales'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          margin: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shadowColor: Colors.black.withOpacity(0.05),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Record Stock Out / Sales',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen),
                    ),
                    const SizedBox(height: 20),

                    // Date and Customer fields
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _selectDate(context),
                            icon: const Icon(Icons.calendar_month,
                                color: AppTheme.primaryGreen),
                            label: Text(
                                'Date: ${_transactionDate.day}/${_transactionDate.month}/${_transactionDate.year}'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _customerController,
                            decoration: const InputDecoration(
                              labelText: 'Customer Name (Optional)',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Medicine Selector
                    DropdownButtonFormField<Medicine>(
                      value: _selectedMedicine,
                      decoration: const InputDecoration(
                        labelText: 'Select Medicine *',
                        prefixIcon: Icon(Icons.medication),
                      ),
                      items: medicines
                          .map((m) =>
                              DropdownMenuItem(value: m, child: Text(m.name)))
                          .toList(),
                      onChanged: _onMedicineChanged,
                      validator: (value) =>
                          value == null ? 'Select medicine' : null,
                    ),
                    const SizedBox(height: 16),

                    // Batch Selector (Only if medicine selected)
                    if (_selectedMedicine != null) ...[
                      DropdownButtonFormField<dynamic>(
                        value: _selectedBatch ?? 'FEFO',
                        decoration: const InputDecoration(
                          labelText: 'Select Batch *',
                          prefixIcon: Icon(Icons.qr_code),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'FEFO',
                            child: Text('Auto-Select (FEFO - Nearest Expiry)',
                                style: TextStyle(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.bold)),
                          ),
                          ...medicineBatches.map(
                            (b) => DropdownMenuItem(
                              value: b,
                              child: Text(
                                  '${b.batchNumber} (Stock: ${b.currentQuantity} | Exp: ${b.expiryDate.day}/${b.expiryDate.month}/${b.expiryDate.year})'),
                            ),
                          ),
                        ],
                        onChanged: _onBatchChanged,
                      ),
                      const SizedBox(height: 16),

                      // Available Stock Info Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _availableQty == 0
                              ? AppTheme.danger.withOpacity(0.1)
                              : AppTheme.primaryGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _availableQty == 0
                                ? AppTheme.danger
                                : AppTheme.primaryGreen,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Available Quantity:',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary),
                            ),
                            Text(
                              '$_availableQty ${_selectedMedicine!.unit}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: _availableQty == 0
                                    ? AppTheme.danger
                                    : AppTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quantity and Selling Price input fields
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              decoration: const InputDecoration(
                                labelText: 'Quantity to Sell *',
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (val) =>
                                  setState(() {}), // Refresh calculations
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Enter qty';
                                final qty = int.tryParse(value);
                                if (qty == null || qty <= 0)
                                  return 'Invalid qty';
                                if (qty > _availableQty) return 'Exceeds stock';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _sellingPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Selling Price (৳) *',
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (val) =>
                                  setState(() {}), // Refresh calculations
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Enter price';
                                if (double.tryParse(value) == null ||
                                    double.parse(value) <= 0)
                                  return 'Invalid price';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Total Amount & Profit Preview
                      if (_quantityController.text.isNotEmpty &&
                          int.tryParse(_quantityController.text) != null &&
                          _sellingPriceController.text.isNotEmpty &&
                          double.tryParse(_sellingPriceController.text) !=
                              null) ...[
                        Builder(
                          builder: (context) {
                            final qty = int.parse(_quantityController.text);
                            final sellPrice =
                                double.parse(_sellingPriceController.text);
                            final total = qty * sellPrice;

                            // Estimate profit for preview (based on selected batch, or first batch in FEFO)
                            double profit = 0.0;
                            if (_selectedBatch != null) {
                              profit =
                                  (sellPrice - _selectedBatch!.buyingPrice) *
                                      qty;
                            } else {
                              // FEFO Estimation
                              var tempQty = qty;
                              final sorted = medicineBatches
                                ..sort((a, b) =>
                                    a.expiryDate.compareTo(b.expiryDate));
                              for (var b in sorted) {
                                if (tempQty <= 0) break;
                                final deduct = b.currentQuantity >= tempQty
                                    ? tempQty
                                    : b.currentQuantity;
                                profit += (sellPrice - b.buyingPrice) * deduct;
                                tempQty -= deduct;
                              }
                            }

                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Total Bill:',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500)),
                                      Text('৳ ${total.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Estimated Profit:',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500)),
                                      Text(
                                        '৳ ${profit.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: profit >= 0
                                              ? AppTheme.success
                                              : AppTheme.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],

                    // Note
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (Optional)',
                        prefixIcon: Icon(Icons.edit_note),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _availableQty == 0 ? null : _saveStockOut,
                        icon: const Icon(Icons.file_download),
                        label: const Text('Save Stock Out'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
