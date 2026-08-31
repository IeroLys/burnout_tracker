import 'package:flutter/foundation.dart';
import '../../data/repositories/checkin_repository.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/preset_repository.dart';
import '../../data/repositories/notification_repository.dart';

class RepositoriesProvider extends ChangeNotifier {
  final CheckInRepository checkInRepo = CheckInRepository();
  final ActivityRepository activityRepo = ActivityRepository();
  final PresetRepository presetRepo = PresetRepository();
  final NotificationRepository notificationRepo = NotificationRepository();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    await checkInRepo.init();
    await activityRepo.init();
    await presetRepo.init();
    await notificationRepo.init();

    // Перенаправляем уведомления от репозиториев в UI
    checkInRepo.addListener(_onRepoChanged);
    activityRepo.addListener(_onRepoChanged);
    presetRepo.addListener(_onRepoChanged);
    notificationRepo.addListener(_onRepoChanged);

    _isInitialized = true;
    notifyListeners();
  }

  void _onRepoChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    checkInRepo.removeListener(_onRepoChanged);
    activityRepo.removeListener(_onRepoChanged);
    presetRepo.removeListener(_onRepoChanged);
    notificationRepo.removeListener(_onRepoChanged);
    super.dispose();
  }
}