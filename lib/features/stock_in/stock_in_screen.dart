import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/medicine.dart';
import '../../models/batch.dart';
import '../../repositories/data_repository.dart';
import '../suppliers/suppliers_screen.dart';

class StockInScreen extends StatefulWidget {
  const StockInScreen({super.key});

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _batchNumberController = TextEditingController();
  final _quantityController = TextEditingController();
  final _buyingPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _transactionDate = DateTime.now();
  DateTime? _mfgDate;
  DateTime? _expiryDate;

  Medicine? _selectedMedicine;
  String? _selectedSupplier;
  Batch? _selectedExistingBatch;
  bool _isNewBatch = true;

  @override
  void dispose() {
    _batchNumberController.dispose();
    _quantityController.dispose();
    _buyingPriceController.dispose();
    _sellingPriceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, String type) async {
    final now = DateTime.now();
    DateTime initial = now;
    if (type == 'tx') initial = _transactionDate;
    if (type == 'mfg') initial = _mfgDate ?? now;
    if (type == 'exp')
      initial = _expiryDate ?? now.add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (type == 'tx') _transactionDate = picked;
        if (type == 'mfg') _mfgDate = picked;
        if (type == 'exp') _expiryDate = picked;
      });
    }
  }

  void _onMedicineChanged(Medicine? med, List<Batch> allBatches) {
    setState(() {
      _selectedMedicine = med;
      _selectedExistingBatch = null;
      _batchNumberController.clear();
      _buyingPriceController.clear();
      _sellingPriceController.clear();
      _mfgDate = null;
      _expiryDate = null;
      _isNewBatch = true;
    });
  }

  void _onBatchChanged(dynamic batchVal) {
    if (batchVal == 'NEW_BATCH') {
      setState(() {
        _selectedExistingBatch = null;
        _batchNumberController.clear();
        _buyingPriceController.clear();
        _sellingPriceController.clear();
        _mfgDate = null;
        _expiryDate = null;
        _isNewBatch = true;
      });
    } else if (batchVal is Batch) {
      setState(() {
        _selectedExistingBatch = batchVal;
        _batchNumberController.text = batchVal.batchNumber;
        _buyingPriceController.text = batchVal.buyingPrice.toString();
        _sellingPriceController.text = batchVal.sellingPrice.toString();
        _mfgDate = batchVal.mfgDate;
        _expiryDate = batchVal.expiryDate;
        _isNewBatch = false;
      });
    }
  }

  void _saveStockIn() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMedicine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a Medicine'),
            backgroundColor: AppTheme.danger),
      );
      return;
    }
    if (_selectedSupplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a Supplier'),
            backgroundColor: AppTheme.danger),
      );
      return;
    }
    if (_isNewBatch) {
      if (_mfgDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select Manufacturing Date'),
              backgroundColor: AppTheme.danger),
        );
        return;
      }
      if (_expiryDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select Expiry Date'),
              backgroundColor: AppTheme.danger),
        );
        return;
      }
      if (_expiryDate!.isBefore(_mfgDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Expiry date cannot be before manufacturing date'),
              backgroundColor: AppTheme.danger),
        );
        return;
      }
    }

    final repo = Provider.of<DataRepository>(context, listen: false);
    final batchNo = _isNewBatch
        ? _batchNumberController.text.trim()
        : _selectedExistingBatch!.batchNumber;
    final qty = int.parse(_quantityController.text);
    final buyPrice = double.parse(_buyingPriceController.text);
    final sellPrice = double.parse(_sellingPriceController.text);

    repo.stockIn(
      supplier: _selectedSupplier!,
      date: _transactionDate,
      medicineId: _selectedMedicine!.id,
      batchNumber: batchNo,
      mfgDate: _mfgDate ?? DateTime.now(),
      expiryDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      quantity: qty,
      buyingPrice: buyPrice,
      sellingPrice: sellPrice,
      note: _noteController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Stock In recorded successfully!'),
          backgroundColor: AppTheme.success),
    );

    // Clear form
    _batchNumberController.clear();
    _quantityController.clear();
    _buyingPriceController.clear();
    _sellingPriceController.clear();
    _noteController.clear();
    setState(() {
      _selectedMedicine = null;
      _selectedExistingBatch = null;
      _mfgDate = null;
      _expiryDate = null;
      _isNewBatch = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final medicines = repo.data.medicines;
    final suppliers = repo.data.suppliers;
    final allBatches = repo.data.batches;

    // Filter batches for selected medicine
    final medicineBatches = _selectedMedicine == null
        ? <Batch>[]
        : allBatches
            .where((b) => b.medicineId == _selectedMedicine!.id)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock In / Purchase'),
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
                      'Record Stock In',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen),
                    ),
                    const SizedBox(height: 20),

                    // Date and Supplier Row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _selectDate(context, 'tx'),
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
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedSupplier,
                                  decoration: const InputDecoration(
                                    labelText: 'Supplier *',
                                  ),
                                  items: suppliers
                                      .map((s) => DropdownMenuItem(
                                          value: s.name, child: Text(s.name)))
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedSupplier = val),
                                  validator: (value) =>
                                      value == null ? 'Select supplier' : null,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline,
                                    color: AppTheme.primaryGreen),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const SuppliersScreen()),
                                  );
                                },
                              ),
                            ],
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
                      onChanged: (med) => _onMedicineChanged(med, allBatches),
                      validator: (value) =>
                          value == null ? 'Select medicine' : null,
                    ),
                    const SizedBox(height: 16),

                    // Batch Selection (Only if medicine is selected)
                    if (_selectedMedicine != null) ...[
                      DropdownButtonFormField<dynamic>(
                        value:
                            _isNewBatch ? 'NEW_BATCH' : _selectedExistingBatch,
                        decoration: const InputDecoration(
                          labelText: 'Select Batch Option *',
                          prefixIcon: Icon(Icons.qr_code),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'NEW_BATCH',
                            child: Text('+ Create New Batch',
                                style: TextStyle(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.bold)),
                          ),
                          ...medicineBatches.map(
                            (b) => DropdownMenuItem(
                              value: b,
                              child: Text(
                                  '${b.batchNumber} (Exp: ${b.expiryDate.day}/${b.expiryDate.month}/${b.expiryDate.year})'),
                            ),
                          ),
                        ],
                        onChanged: _onBatchChanged,
                      ),
                      const SizedBox(height: 16),

                      // Custom Batch Number Input (If new batch selected)
                      if (_isNewBatch) ...[
                        TextFormField(
                          controller: _batchNumberController,
                          decoration: const InputDecoration(
                            labelText: 'New Batch Number *',
                            prefixIcon: Icon(Icons.edit_note),
                          ),
                          validator: (value) => _isNewBatch &&
                                  (value == null || value.trim().isEmpty)
                              ? 'Enter batch number'
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Mfg Date and Expiry Date for new batch
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _selectDate(context, 'mfg'),
                                icon: const Icon(Icons.calendar_month,
                                    color: AppTheme.primaryGreen),
                                label: Text(_mfgDate == null
                                    ? 'Mfg Date *'
                                    : 'Mfg: ${_mfgDate!.day}/${_mfgDate!.month}/${_mfgDate!.year}'),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _selectDate(context, 'exp'),
                                icon: const Icon(Icons.calendar_today,
                                    color: AppTheme.primaryGreen),
                                label: Text(_expiryDate == null
                                    ? 'Expiry Date *'
                                    : 'Exp: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Quantity, Buying Price, Selling Price
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              decoration: const InputDecoration(
                                labelText: 'Quantity *',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return 'Enter qty';
                                if (int.tryParse(value) == null ||
                                    int.parse(value) <= 0) return 'Invalid qty';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _buyingPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Buying Price (৳) *',
                              ),
                              keyboardType: TextInputType.number,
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
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _sellingPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Selling Price (৳) *',
                              ),
                              keyboardType: TextInputType.number,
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

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _saveStockIn,
                        icon: const Icon(Icons.file_upload),
                        label: const Text('Save Stock In'),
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
