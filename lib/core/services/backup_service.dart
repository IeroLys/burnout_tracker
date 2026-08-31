import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/repositories_provider.dart';

class BackupService {
  static Future<void> exportData(RepositoriesProvider repos) async {
    final data = {
      'checkIns': repos.checkInRepo.getAll().map((c) => {
        'id': c.id,
        'timestamp': c.timestamp.toIso8601String(),
        'typeIndex': c.typeIndex,
        'energy': c.energy,
        'mood': c.mood,
        'sleep': c.sleep,
      }).toList(),
      'activityInstances': repos.activityRepo.getAll().map((a) => {
        'id': a.id,
        'timestamp': a.timestamp.toIso8601String(),
        'name': a.name,
        'typeIndex': a.typeIndex,
        'weight': a.weight,
        'presetId': a.presetId,
      }).toList(),
      'presetActivities': repos.presetRepo.getAll().map((p) => {
        'id': p.id,
        'name': p.name,
        'isDefault': p.isDefault,
        'typeIndex': p.typeIndex,
        'emoji': p.emoji,
      }).toList(),
      'notifications': repos.notificationRepo.getAll().map((n) => {
        'id': n.id,
        'time': n.time,
        'message': n.message,
        'enabled': n.enabled,
      }).toList(),
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/inbalance_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonString);

    await Share.shareXFiles([XFile(file.path)], text: 'InBalance Backup');
  }

  static Future<bool> importData(RepositoriesProvider repos) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return false;

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final data = jsonDecode(jsonString) as Map<String, dynamic>;

      // Очищаем текущие данные
      await repos.checkInRepo.clearAll();
      await repos.activityRepo.clearAll();
      await repos.presetRepo.clearAll();
      await repos.notificationRepo.clearAll();

      // Импортируем check-ins
      if (data.containsKey('checkIns')) {
        for (final item in data['checkIns']) {
          await repos.checkInRepo.importFromJson(item);
        }
      }

      // Импортируем activity instances
      if (data.containsKey('activityInstances')) {
        for (final item in data['activityInstances']) {
          await repos.activityRepo.importFromJson(item);
        }
      }

      // Импортируем preset activities
      if (data.containsKey('presetActivities')) {
        for (final item in data['presetActivities']) {
          await repos.presetRepo.importFromJson(item);
        }
      }

      // Импортируем notifications
      if (data.containsKey('notifications')) {
        for (final item in data['notifications']) {
          await repos.notificationRepo.importFromJson(item);
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }
}