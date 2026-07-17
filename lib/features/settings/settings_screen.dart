import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../app/theme.dart';
import '../../repositories/data_repository.dart';
import '../auth/auth_provider.dart';
import '../../core/utils/password_hash.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  // Settings controllers
  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _currencyController = TextEditingController();
  final _defaultUnitController = TextEditingController();
  final _expiryAlertDaysController = TextEditingController();

  // Change Password controllers
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final repo = Provider.of<DataRepository>(context, listen: false);
    final s = repo.data.settings;
    _businessNameController.text = s.businessName;
    _ownerNameController.text = s.ownerName;
    _phoneController.text = s.phone;
    _addressController.text = s.address;
    _currencyController.text = s.currencySymbol;
    _defaultUnitController.text = s.defaultUnit;
    _expiryAlertDaysController.text = s.expiryAlertDays.toString();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _currencyController.dispose();
    _defaultUnitController.dispose();
    _expiryAlertDaysController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    if (!_formKey.currentState!.validate()) return;

    final repo = Provider.of<DataRepository>(context, listen: false);
    final updated = repo.data.settings.copyWith(
      businessName: _businessNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      currencySymbol: _currencyController.text.trim(),
      defaultUnit: _defaultUnitController.text.trim(),
      expiryAlertDays: int.tryParse(_expiryAlertDaysController.text) ?? 30,
    );

    repo.updateSettings(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Settings saved successfully!'),
          backgroundColor: AppTheme.success),
    );
  }

  void _showChangePasswordDialog() {
    _oldPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _oldPasswordController,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current Password'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Confirm New Password'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              final repo = Provider.of<DataRepository>(context, listen: false);

              // Validate current password
              final oldHash = repo.data.settings.passwordHash;
              if (hashPassword(_oldPasswordController.text) != oldHash) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Incorrect current password.'),
                      backgroundColor: AppTheme.danger),
                );
                return;
              }

              if (_newPasswordController.text.isEmpty ||
                  _newPasswordController.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('New password must be at least 4 characters.'),
                      backgroundColor: AppTheme.danger),
                );
                return;
              }

              if (_newPasswordController.text !=
                  _confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Passwords do not match.'),
                      backgroundColor: AppTheme.danger),
                );
                return;
              }

              await auth.changePassword(_newPasswordController.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Password changed successfully!'),
                    backgroundColor: AppTheme.success),
              );
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  // Backup Export
  Future<void> _exportBackup() async {
    final repo = Provider.of<DataRepository>(context, listen: false);
    final dataJson = jsonEncode(repo.data.toJson());
    final timestamp =
        DateTime.now().toIso8601String().replaceAll(':', '_').split('.').first;

    try {
      String? selectedPath;
      if (Platform.isWindows) {
        selectedPath = await FilePicker.platform.saveFile(
          dialogTitle: 'Select backup save location',
          fileName: 'animal_care_stock_backup_$timestamp.json',
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
      } else {
        // Android or mobile download path
        final extDir = await getExternalStorageDirectory();
        if (extDir != null) {
          selectedPath =
              '${extDir.path}/animal_care_stock_backup_$timestamp.json';
        }
      }

      if (selectedPath != null) {
        final file = File(selectedPath);
        await file.writeAsString(dataJson);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Backup exported successfully to:\n$selectedPath'),
              backgroundColor: AppTheme.success),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppTheme.danger),
      );
    }
  }

  // Backup Import
  Future<void> _importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final file = File(filePath);
        final content = await file.readAsString();

        // Validate format before restoring
        final Map<String, dynamic> decoded = jsonDecode(content);
        if (!decoded.containsKey('schemaVersion') ||
            !decoded.containsKey('settings')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Error: Invalid backup file format!'),
                backgroundColor: AppTheme.danger),
          );
          return;
        }

        // Show backup summary
        final schema = decoded['schemaVersion'] ?? 0;
        final medicinesCount = (decoded['medicines'] as List?)?.length ?? 0;
        final batchesCount = (decoded['batches'] as List?)?.length ?? 0;
        final business = decoded['settings']?['businessName'] ?? 'Unknown';

        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirm Restore'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Are you sure you want to restore this backup? Current data will be overwritten and backed up.',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 16),
                Text('Backup Details:'),
                Text('• Business: $business'),
                Text('• Medicines: $medicinesCount'),
                Text('• Batches: $batchesCount'),
                Text('• Schema Version: $schema'),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
                child: const Text('Restore Data'),
              ),
            ],
          ),
        );

        if (proceed == true) {
          final repo = Provider.of<DataRepository>(context, listen: false);
          final success = await repo.importBackupData(content);

          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Data restored successfully! App reloaded.'),
                  backgroundColor: AppTheme.success),
            );
            // Refresh fields in settings screen
            final s = repo.data.settings;
            _businessNameController.text = s.businessName;
            _ownerNameController.text = s.ownerName;
            _phoneController.text = s.phone;
            _addressController.text = s.address;
            _currencyController.text = s.currencySymbol;
            _defaultUnitController.text = s.defaultUnit;
            _expiryAlertDaysController.text = s.expiryAlertDays.toString();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Failed to restore data.'),
                  backgroundColor: AppTheme.danger),
            );
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Import error: $e'),
            backgroundColor: AppTheme.danger),
      );
    }
  }

  // Restore Automatic Backup
  Future<void> _restoreAutoBackup() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Automatic Backup'),
        content: const Text(
            'Are you sure you want to restore the latest automatic backup? Current data will be replaced.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (proceed == true) {
      final repo = Provider.of<DataRepository>(context, listen: false);
      final success = await repo.restoreAutomaticBackup();
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Automatic backup restored successfully!'),
              backgroundColor: AppTheme.success),
        );
        // Refresh fields
        final s = repo.data.settings;
        setState(() {
          _businessNameController.text = s.businessName;
          _ownerNameController.text = s.ownerName;
          _phoneController.text = s.phone;
          _addressController.text = s.address;
          _currencyController.text = s.currencySymbol;
          _defaultUnitController.text = s.defaultUnit;
          _expiryAlertDaysController.text = s.expiryAlertDays.toString();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('No valid automatic backup found or failed to restore.'),
              backgroundColor: AppTheme.danger),
        );
      }
    }
  }

  // Reset All Data
  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
            'WARNING: This will delete ALL medicines, suppliers, batches, and transactions, and restore sample data. A backup will be created automatically. Proceed?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('RESET ALL'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = Provider.of<DataRepository>(context, listen: false);
      await repo.resetAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('All data has been reset to defaults.'),
            backgroundColor: AppTheme.success),
      );
      // Refresh fields
      final s = repo.data.settings;
      setState(() {
        _businessNameController.text = s.businessName;
        _ownerNameController.text = s.ownerName;
        _phoneController.text = s.phone;
        _addressController.text = s.address;
        _currencyController.text = s.currencySymbol;
        _defaultUnitController.text = s.defaultUnit;
        _expiryAlertDaysController.text = s.expiryAlertDays.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Settings'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Settings Form
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Business & Inventory Info',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreen),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _businessNameController,
                            decoration: const InputDecoration(
                                labelText: 'Business Name *',
                                prefixIcon: Icon(Icons.business)),
                            validator: (val) =>
                                val == null || val.trim().isEmpty
                                    ? 'Enter business name'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _ownerNameController,
                                  decoration: const InputDecoration(
                                      labelText: 'Owner Name *',
                                      prefixIcon: Icon(Icons.person)),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty
                                          ? 'Enter owner name'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  decoration: const InputDecoration(
                                      labelText: 'Phone Number',
                                      prefixIcon: Icon(Icons.phone)),
                                  keyboardType: TextInputType.phone,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                                labelText: 'Address',
                                prefixIcon: Icon(Icons.location_on)),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _currencyController,
                                  decoration: const InputDecoration(
                                      labelText: 'Currency Symbol *',
                                      prefixIcon: Icon(Icons.monetization_on)),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty
                                          ? 'Enter currency'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _defaultUnitController,
                                  decoration: const InputDecoration(
                                      labelText: 'Default Stock Unit *',
                                      prefixIcon: Icon(Icons.scale)),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty
                                          ? 'Enter default unit'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _expiryAlertDaysController,
                                  decoration: const InputDecoration(
                                      labelText: 'Expiry Alert Days *',
                                      prefixIcon: Icon(Icons.timer)),
                                  keyboardType: TextInputType.number,
                                  validator: (val) {
                                    if (val == null || val.isEmpty)
                                      return 'Enter alert days';
                                    if (int.tryParse(val) == null ||
                                        int.parse(val) <= 0)
                                      return 'Invalid days';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _saveSettings,
                              icon: const Icon(Icons.save),
                              label: const Text('Save Settings'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Password Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Security & Login Password',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Manage your local offline password. Be sure to remember your password, as data is kept fully offline.',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _showChangePasswordDialog,
                          icon: const Icon(Icons.lock_reset,
                              color: AppTheme.primaryGreen),
                          label: const Text('Change Local Password'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Backup and Restore Card
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Backup & Restore Management',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Import and Export inventory backups as JSON to migrate data manually between Windows and Android.',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _exportBackup,
                                icon: const Icon(Icons.upload),
                                label: const Text('Export Backup'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryGreen),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _importBackup,
                                icon: const Icon(Icons.download),
                                label: const Text('Import Backup'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff2d9cdb)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _restoreAutoBackup,
                                icon: const Icon(Icons.restore,
                                    color: Colors.indigo),
                                label: const Text('Restore Auto Backup',
                                    style: TextStyle(color: Colors.indigo)),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _resetData,
                                icon: const Icon(Icons.delete_forever,
                                    color: AppTheme.danger),
                                label: const Text('Reset All Data',
                                    style: TextStyle(color: AppTheme.danger)),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // About section
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Animal Care Stock Management System',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        'Version 1.0.0 (Production-Ready Offline Build)',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary),
                      ),
                      Text(
                        'Built with Flutter, Dart & local JSON storage',
                        style: TextStyle(
                            fontSize: 10, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
