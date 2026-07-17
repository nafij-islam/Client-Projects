import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../models/app_data.dart';

class StorageService {
  static const String _mainFileName = 'animal_care_stock_data.json';
  static const String _backupFileName = 'animal_care_stock_backup.json';
  static const String _tempFileName = 'animal_care_stock_temp.json';

  Future<File> getFile(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  Future<bool> backupExists() async {
    final file = await getFile(_backupFileName);
    return await file.exists();
  }

  Future<bool> restoreBackup() async {
    try {
      final mainFile = await getFile(_mainFileName);
      final backupFile = await getFile(_backupFileName);
      if (await backupFile.exists()) {
        await backupFile.copy(mainFile.path);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<AppData> loadData() async {
    final mainFile = await getFile(_mainFileName);
    final backupFile = await getFile(_backupFileName);

    if (await mainFile.exists()) {
      try {
        final content = await mainFile.readAsString();
        final jsonMap = jsonDecode(content) as Map<String, dynamic>;
        return AppData.fromJson(jsonMap);
      } catch (e) {
        // Main file corrupted, try backup
        if (await backupFile.exists()) {
          try {
            final content = await backupFile.readAsString();
            final jsonMap = jsonDecode(content) as Map<String, dynamic>;
            // Recover: Copy backup to main
            await backupFile.copy(mainFile.path);
            return AppData.fromJson(jsonMap);
          } catch (backupErr) {
            // Backup also failed
            return AppData.empty();
          }
        }
        return AppData.empty();
      }
    } else {
      // First launch, if backup exists recover from it
      if (await backupFile.exists()) {
        try {
          final content = await backupFile.readAsString();
          final jsonMap = jsonDecode(content) as Map<String, dynamic>;
          await backupFile.copy(mainFile.path);
          return AppData.fromJson(jsonMap);
        } catch (_) {}
      }
      // Otherwise return empty AppData (will be initialized with defaults)
      final emptyData = AppData.empty();
      await saveData(emptyData);
      return emptyData;
    }
  }

  Future<bool> saveData(AppData data) async {
    try {
      final mainFile = await getFile(_mainFileName);
      final backupFile = await getFile(_backupFileName);
      final tempFile = await getFile(_tempFileName);

      // Serialize data
      final jsonString = jsonEncode(data.toJson());

      // 1. Write to temp file
      await tempFile.writeAsString(jsonString);

      // 2. Validate temp file contents
      final tempContent = await tempFile.readAsString();
      final decoded = jsonDecode(tempContent);
      if (decoded is! Map<String, dynamic> ||
          !decoded.containsKey('schemaVersion')) {
        throw Exception("Invalid schema detected in temporary file.");
      }

      // 3. Rename current main file to backup if it exists
      if (await mainFile.exists()) {
        if (await backupFile.exists()) {
          await backupFile.delete();
        }
        await mainFile.rename(backupFile.path);
      }

      // 4. Move temp file to main file
      await tempFile.rename(mainFile.path);
      return true;
    } catch (e) {
      // Failed to save, don't corrupt main data
      return false;
    }
  }

  Future<void> clearAllData() async {
    final mainFile = await getFile(_mainFileName);
    final backupFile = await getFile(_backupFileName);
    final tempFile = await getFile(_tempFileName);

    if (await mainFile.exists()) await mainFile.delete();
    if (await backupFile.exists()) await backupFile.delete();
    if (await tempFile.exists()) await tempFile.delete();
  }

  Future<String> exportBackupPath() async {
    final mainFile = await getFile(_mainFileName);
    if (await mainFile.exists()) {
      return mainFile.path;
    }
    throw Exception("No data file found to export.");
  }
}
