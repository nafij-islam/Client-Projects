import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/medicine.dart';
import '../../repositories/data_repository.dart';

class AddEditMedicineScreen extends StatefulWidget {
  final Medicine? medicineToEdit;

  const AddEditMedicineScreen({super.key, this.medicineToEdit});

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _batchNumberController = TextEditingController();
  final _buyingPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _openingQuantityController = TextEditingController(text: '0');
  final _minStockController = TextEditingController(text: '5');
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  String? _selectedUnit = 'Pcs';
  DateTime? _mfgDate;
  DateTime? _expiryDate;

  bool get _isEditMode => widget.medicineToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final med = widget.medicineToEdit!;
      _nameController.text = med.name;
      _companyController.text = med.company;
      _minStockController.text = med.minStockLevel.toString();
      _descriptionController.text = med.description;
      _selectedCategory = med.category;
      _selectedUnit = med.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _batchNumberController.dispose();
    _buyingPriceController.dispose();
    _sellingPriceController.dispose();
    _openingQuantityController.dispose();
    _minStockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isMfg) async {
    final now = DateTime.now();
    final initial = isMfg
        ? (_mfgDate ?? now)
        : (_expiryDate ?? now.add(const Duration(days: 365)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isMfg) {
          _mfgDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  void _saveMedicine() {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEditMode) {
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

    if (_isEditMode) {
      // Edit mode logic
      final updatedMed = widget.medicineToEdit!.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory ?? 'Injections',
        company: _companyController.text.trim(),
        unit: _selectedUnit ?? 'Pcs',
        minStockLevel: int.tryParse(_minStockController.text) ?? 5,
        description: _descriptionController.text.trim(),
      );
      repo.editMedicine(updatedMed);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Medicine updated successfully!'),
            backgroundColor: AppTheme.success),
      );
      Navigator.pop(context);
    } else {
      // Add mode logic
      final medId = 'med_${DateTime.now().millisecondsSinceEpoch}';
      final newMed = Medicine(
        id: medId,
        name: _nameController.text.trim(),
        category: _selectedCategory ?? 'Injections',
        company: _companyController.text.trim(),
        unit: _selectedUnit ?? 'Pcs',
        minStockLevel: int.tryParse(_minStockController.text) ?? 5,
        description: _descriptionController.text.trim(),
      );

      final batchNo = _batchNumberController.text.trim();
      final buyPrice = double.tryParse(_buyingPriceController.text) ?? 0.0;
      final sellPrice = double.tryParse(_sellingPriceController.text) ?? 0.0;
      final qty = int.tryParse(_openingQuantityController.text) ?? 0;

      final success = repo.addMedicine(
        newMed,
        batchNumber: batchNo,
        mfgDate: _mfgDate,
        expiryDate: _expiryDate,
        buyingPrice: buyPrice,
        sellingPrice: sellPrice,
        openingQuantity: qty,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Medicine saved successfully!'),
              backgroundColor: AppTheme.success),
        );
        // Clear form
        _nameController.clear();
        _companyController.clear();
        _batchNumberController.clear();
        _buyingPriceController.clear();
        _sellingPriceController.clear();
        _openingQuantityController.text = '0';
        _minStockController.text = '5';
        _descriptionController.clear();
        setState(() {
          _mfgDate = null;
          _expiryDate = null;
        });
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Error: Duplicate medicine/batch combination or already exists.'),
              backgroundColor: AppTheme.danger),
        );
      }
    }
  }

  void _showDeleteConfirmation(Medicine med) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: Text(
            'Are you sure you want to delete ${med.name}? This will remove all associated batches and transactions!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<DataRepository>(context, listen: false)
                  .deleteMedicine(med.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Medicine deleted successfully'),
                    backgroundColor: AppTheme.success),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(bool isDesktop) {
    final repo = Provider.of<DataRepository>(context);
    final categories = repo.data.categories;
    final units = ['Pcs', 'Bottle', 'Box', 'Strip', 'Vial', 'Syrup Pack'];

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditMode ? 'Edit Medicine Details' : 'Add New Medicine',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen),
            ),
            const SizedBox(height: 20),

            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                prefixIcon: Icon(Icons.medication),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter medicine name'
                  : null,
            ),
            const SizedBox(height: 16),

            // Responsive row for Category and Company
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory ??
                        (categories.isNotEmpty ? categories.first : null),
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: categories
                        .map((cat) =>
                            DropdownMenuItem(value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    validator: (value) =>
                        value == null ? 'Select category' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _companyController,
                    decoration: const InputDecoration(
                      labelText: 'Company / Brand *',
                      prefixIcon: Icon(Icons.business),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter company'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Responsive row for Unit and Min Stock Level
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: 'Unit *',
                      prefixIcon: Icon(Icons.scale),
                    ),
                    items: units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedUnit = val),
                    validator: (value) => value == null ? 'Select unit' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _minStockController,
                    decoration: const InputDecoration(
                      labelText: 'Min Stock Level *',
                      prefixIcon: Icon(Icons.trending_down),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Enter min stock';
                      if (int.tryParse(value) == null)
                        return 'Enter valid integer';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Batch Section (Visible only when ADDING new medicine)
            if (!_isEditMode) ...[
              const Divider(height: 32),
              const Text(
                'Opening Batch Information',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _batchNumberController,
                decoration: const InputDecoration(
                  labelText: 'Batch Number *',
                  prefixIcon: Icon(Icons.qr_code),
                ),
                validator: (value) =>
                    !_isEditMode && (value == null || value.trim().isEmpty)
                        ? 'Enter batch number'
                        : null,
              ),
              const SizedBox(height: 16),

              // Mfg Date & Expiry Date Pickers
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectDate(context, true),
                      icon: const Icon(Icons.calendar_month,
                          color: AppTheme.primaryGreen),
                      label: Text(_mfgDate == null
                          ? 'Mfg Date *'
                          : 'Mfg: ${_mfgDate!.day}/${_mfgDate!.month}/${_mfgDate!.year}'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectDate(context, false),
                      icon: const Icon(Icons.calendar_today,
                          color: AppTheme.primaryGreen),
                      label: Text(_expiryDate == null
                          ? 'Expiry Date *'
                          : 'Exp: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quantity, Buying Price, Selling Price
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _openingQuantityController,
                      decoration:
                          const InputDecoration(labelText: 'Opening Qty *'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Enter quantity';
                        if (int.tryParse(value) == null)
                          return 'Enter valid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _buyingPriceController,
                      decoration: const InputDecoration(
                          labelText: 'Buying Price (৳) *'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Enter price';
                        if (double.tryParse(value) == null)
                          return 'Enter valid decimal';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _sellingPriceController,
                      decoration: const InputDecoration(
                          labelText: 'Selling Price (৳) *'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Enter price';
                        if (double.tryParse(value) == null)
                          return 'Enter valid decimal';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saveMedicine,
                icon: const Icon(Icons.save),
                label: const Text('Save Medicine'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicineList(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final medicines = repo.data.medicines;

    if (medicines.isEmpty) {
      return const Center(
          child: Text('No medicines added yet. Use the form to add one.'));
    }

    return ListView.builder(
      itemCount: medicines.length,
      itemBuilder: (context, index) {
        final med = medicines[index];
        final totalStock = repo.getAvailableStock(med.id);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
              child: const Icon(Icons.medication, color: AppTheme.primaryGreen),
            ),
            title: Text(med.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${med.company} | ${med.category}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$totalStock ${med.unit}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: totalStock <= med.minStockLevel
                            ? AppTheme.danger
                            : AppTheme.textPrimary,
                      ),
                    ),
                    if (totalStock <= med.minStockLevel)
                      const Text('Low Stock',
                          style:
                              TextStyle(fontSize: 10, color: AppTheme.danger)),
                  ],
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddEditMedicineScreen(medicineToEdit: med),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.danger),
                  onPressed: () => _showDeleteConfirmation(med),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;

    // In edit mode or standalone push route, just show the form
    if (_isEditMode || Navigator.canPop(context)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_isEditMode ? 'Edit Medicine' : 'Add Medicine'),
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            margin: const EdgeInsets.symmetric(vertical: 24),
            child: Card(
              elevation: 4,
              shadowColor: Colors.black.withOpacity(0.05),
              child: _buildForm(isDesktop),
            ),
          ),
        ),
      );
    }

    // Otherwise, show tab/split layout: List + Form
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Medicines Management'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: isDesktop
          ? Row(
              children: [
                // List Pane
                Expanded(
                  flex: 3,
                  child: _buildMedicineList(context),
                ),
                const VerticalDivider(
                    width: 1, thickness: 1, color: Colors.black12),
                // Form Pane
                Expanded(
                  flex: 2,
                  child: Container(
                    color: AppTheme.surface,
                    child: _buildForm(isDesktop),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(
                  child: _buildMedicineList(context),
                ),
              ],
            ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddEditMedicineScreen()),
                );
              },
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
