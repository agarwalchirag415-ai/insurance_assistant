import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool darkMode;
  final String agentName;
  final String agencyName;
  final bool notificationsEnabled;
  final int dailyDigestHour;

  const AppSettings({
    required this.darkMode,
    required this.agentName,
    required this.agencyName,
    required this.notificationsEnabled,
    required this.dailyDigestHour,
  });

  AppSettings copyWith({
    bool? darkMode,
    String? agentName,
    String? agencyName,
    bool? notificationsEnabled,
    int? dailyDigestHour,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      agentName: agentName ?? this.agentName,
      agencyName: agencyName ?? this.agencyName,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyDigestHour: dailyDigestHour ?? this.dailyDigestHour,
    );
  }

  static const initial = AppSettings(
    darkMode: false,
    agentName: 'Insurance Advisor',
    agencyName: '',
    notificationsEnabled: true,
    dailyDigestHour: 9,
  );
}

class SettingsService {
  static const _kDark = 'darkMode';
  static const _kAgent = 'agentName';
  static const _kAgency = 'agencyName';
  static const _kNotif = 'notifEnabled';
  static const _kHour = 'digestHour';

  final SharedPreferences _prefs;
  SettingsService(this._prefs);

  AppSettings load() => AppSettings(
        darkMode: _prefs.getBool(_kDark) ?? false,
        agentName: _prefs.getString(_kAgent) ?? AppSettings.initial.agentName,
        agencyName:
            _prefs.getString(_kAgency) ?? AppSettings.initial.agencyName,
        notificationsEnabled: _prefs.getBool(_kNotif) ?? true,
        dailyDigestHour: _prefs.getInt(_kHour) ?? 9,
      );

  Future<void> save(AppSettings s) async {
    await _prefs.setBool(_kDark, s.darkMode);
    await _prefs.setString(_kAgent, s.agentName);
    await _prefs.setString(_kAgency, s.agencyName);
    await _prefs.setBool(_kNotif, s.notificationsEnabled);
    await _prefs.setInt(_kHour, s.dailyDigestHour);
  }
}
