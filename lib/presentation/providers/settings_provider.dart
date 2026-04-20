import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/backup_service.dart';
import '../../core/services/csv_service.dart';
import '../../core/services/launch_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/settings_service.dart';

final settingsServiceProvider = Provider<SettingsService>((_) {
  throw UnimplementedError('Override in main()');
});

final notificationServiceProvider = Provider<NotificationService>((_) {
  throw UnimplementedError('Override in main()');
});

final launchServiceProvider = Provider<LaunchService>((_) => LaunchService());
final csvServiceProvider = Provider<CsvService>((_) => CsvService());
final backupServiceProvider = Provider<BackupService>((_) => BackupService());

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SettingsService _service;
  SettingsNotifier(this._service) : super(_service.load());

  Future<void> update(AppSettings s) async {
    state = s;
    await _service.save(s);
  }

  Future<void> toggleDarkMode(bool v) =>
      update(state.copyWith(darkMode: v));

  Future<void> setProfile({String? name, String? agency}) =>
      update(state.copyWith(agentName: name, agencyName: agency));

  Future<void> setNotifications(bool enabled) =>
      update(state.copyWith(notificationsEnabled: enabled));

  Future<void> setDigestHour(int hour) =>
      update(state.copyWith(dailyDigestHour: hour));
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(settingsServiceProvider));
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).darkMode ? ThemeMode.dark : ThemeMode.light;
});
