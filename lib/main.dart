import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/auth_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/settings_service.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/client_local_datasource.dart';
import 'data/datasources/note_local_datasource.dart';
import 'data/models/client_model.dart';
import 'data/models/note_model.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/client_provider.dart';
import 'presentation/providers/note_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ClientModelAdapter());
  Hive.registerAdapter(NoteModelAdapter());
  final clientBox =
      await Hive.openBox<ClientModel>(ClientLocalDataSource.boxName);
  final noteBox = await Hive.openBox<NoteModel>(NoteLocalDataSource.boxName);
  final prefs = await SharedPreferences.getInstance();
  final settingsService = SettingsService(prefs);
  final authService = AuthService(prefs);
  final notifService = NotificationService();
  await notifService.init();

  runApp(
    ProviderScope(
      overrides: [
        clientBoxProvider.overrideWithValue(clientBox),
        noteBoxProvider.overrideWithValue(noteBox),
        settingsServiceProvider.overrideWithValue(settingsService),
        authServiceProvider.overrideWithValue(authService),
        notificationServiceProvider.overrideWithValue(notifService),
      ],
      child: const InsuranceAgentApp(),
    ),
  );
}

class InsuranceAgentApp extends ConsumerWidget {
  const InsuranceAgentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Insurance Agent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: const AuthGate(),
    );
  }
}
