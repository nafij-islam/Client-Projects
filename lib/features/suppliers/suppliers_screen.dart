import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../models/supplier.dart';
import '../../repositories/data_repository.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();

  // Form controllers
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  String _searchQuery = '';
  Supplier? _editingSupplier;

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveSupplier() {
    if (!_formKey.currentState!.validate()) return;

    final repo = Provider.of<DataRepository>(context, listen: false);

    if (_editingSupplier != null) {
      // Edit
      final updated = _editingSupplier!.copyWith(
        name: _nameController.text.trim(),
        companyName: _companyController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
      );
      repo.editSupplier(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Supplier updated successfully!'),
            backgroundColor: AppTheme.success),
      );
    } else {
      // Add
      final newSup = Supplier(
        id: 'sup_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        companyName: _companyController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
      );
      repo.addSupplier(newSup);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Supplier added successfully!'),
            backgroundColor: AppTheme.success),
      );
    }

    _clearForm();
  }

  void _clearForm() {
    _nameController.clear();
    _companyController.clear();
    _phoneController.clear();
    _emailController.clear();
    _addressController.clear();
    _notesController.clear();
    setState(() {
      _editingSupplier = null;
    });
  }

  void _startEdit(Supplier sup) {
    setState(() {
      _editingSupplier = sup;
      _nameController.text = sup.name;
      _companyController.text = sup.companyName;
      _phoneController.text = sup.phone;
      _emailController.text = sup.email;
      _addressController.text = sup.address;
      _notesController.text = sup.notes;
    });
  }

  void _confirmDelete(Supplier sup) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Supplier'),
        content: Text('Are you sure you want to delete ${sup.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<DataRepository>(context, listen: false)
                  .deleteSupplier(sup.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Supplier deleted'),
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

  // Opens supplier detail modal sheet
  void _showSupplierDetails(Supplier sup) {
    final repo = Provider.of<DataRepository>(context, listen: false);
    final history = repo.data.transactions
        .where((t) => t.type == 'IN' && t.partnerName == sup.name)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                sup.name,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen),
              ),
              Text(
                'Company: ${sup.companyName}',
                style: const TextStyle(
                    fontSize: 14, color: AppTheme.textSecondary),
              ),
              const Divider(height: 24),

              // Bio details
              Row(children: [
                const Icon(Icons.phone, size: 18),
                const SizedBox(width: 8),
                Text(sup.phone)
              ]),
              if (sup.email.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.email, size: 18),
                  const SizedBox(width: 8),
                  Text(sup.email)
                ]),
              ],
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.location_on, size: 18),
                const SizedBox(width: 8),
                Text(sup.address)
              ]),
              if (sup.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Notes: ${sup.notes}',
                    style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: AppTheme.textSecondary)),
              ],
              const Divider(height: 32),

              // Stock In History title
              const Text(
                'Stock-In / Purchase History',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 12),

              // History list
              Expanded(
                child: history.isEmpty
                    ? const Center(
                        child: Text('No stock-in history from this supplier.'))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: history.length,
                        itemBuilder: (context, index) {
                          final tx = history[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.download,
                                  color: AppTheme.primaryGreen),
                              title: Text(tx.medicineName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  'Batch: ${tx.batchNumber} | Qty: ${tx.quantity}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '৳ ${(tx.price * tx.quantity).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textSecondary),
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
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editingSupplier == null ? 'Add Supplier' : 'Edit Supplier',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryGreen),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Supplier Name *', prefixIcon: Icon(Icons.person)),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _companyController,
              decoration: const InputDecoration(
                  labelText: 'Company Represented *',
                  prefixIcon: Icon(Icons.business)),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter company' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                  labelText: 'Phone Number *', prefixIcon: Icon(Icons.phone)),
              keyboardType: TextInputType.phone,
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter phone' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Email Address (Optional)',
                  prefixIcon: Icon(Icons.email)),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                  labelText: 'Address *', prefixIcon: Icon(Icons.location_on)),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter address' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                  labelText: 'Notes', prefixIcon: Icon(Icons.edit_note)),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (_editingSupplier != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearForm,
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveSupplier,
                    child: Text(_editingSupplier == null ? 'Save' : 'Update'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context);
    final suppliers = repo.data.suppliers;
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;

    // Filter suppliers
    final filtered = suppliers.where((sup) {
      final query = _searchQuery.toLowerCase().trim();
      return sup.name.toLowerCase().contains(query) ||
          sup.companyName.toLowerCase().contains(query) ||
          sup.phone.contains(query);
    }).toList();

    final supplierListWidget = Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search suppliers by name, company, phone...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No suppliers found.'))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final sup = filtered[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: ListTile(
                        onTap: () => _showSupplierDetails(sup),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryGreen.withOpacity(0.1),
                          child: const Icon(Icons.person,
                              color: AppTheme.primaryGreen),
                        ),
                        title: Text(sup.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${sup.companyName} | ${sup.phone}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _startEdit(sup),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: AppTheme.danger),
                              onPressed: () => _confirmDelete(sup),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        )
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers Registry'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: isDesktop
          ? Row(
              children: [
                Expanded(flex: 3, child: supplierListWidget),
                const VerticalDivider(
                    width: 1, thickness: 1, color: Colors.black12),
                Expanded(
                    flex: 2,
                    child: Container(
                        color: AppTheme.surface, child: _buildForm())),
              ],
            )
          : Column(
              children: [
                Expanded(child: supplierListWidget),
                // Show form at bottom on mobile only if editing, else use drawer/sheet
                if (_editingSupplier != null)
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border:
                          const Border(top: BorderSide(color: Colors.black12)),
                    ),
                    child: _buildForm(),
                  ),
              ],
            ),
      floatingActionButton: !isDesktop && _editingSupplier == null
          ? FloatingActionButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24))),
                  builder: (ctx) => Padding(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.of(ctx).viewInsets.bottom),
                    child: _buildForm(),
                  ),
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
