import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/backup_service.dart';
import '../providers/auth_provider.dart';
import '../providers/client_provider.dart';
import '../providers/note_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notif = ref.watch(notificationServiceProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (user != null)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.12),
                  child: Text(
                    user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(user.email,
                    style: const TextStyle(fontSize: 12.5)),
                trailing: TextButton.icon(
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Sign out'),
                  onPressed: () async {
                    final ok = await _confirm(context,
                        title: 'Sign out?',
                        body: 'You will need to log in again to access this workspace.');
                    if (ok) await ref.read(authProvider.notifier).logout();
                  },
                ),
              ),
            ),
          _SectionLabel('Profile'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Agent name'),
            subtitle: Text(settings.agentName),
            trailing: const Icon(Icons.edit, size: 18),
            onTap: () => _editText(
              context,
              title: 'Agent name',
              initial: settings.agentName,
              onSave: (v) =>
                  ref.read(settingsProvider.notifier).setProfile(name: v),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.business_outlined),
            title: const Text('Agency name'),
            subtitle: Text(settings.agencyName.isEmpty
                ? 'Tap to add'
                : settings.agencyName),
            trailing: const Icon(Icons.edit, size: 18),
            onTap: () => _editText(
              context,
              title: 'Agency name',
              initial: settings.agencyName,
              onSave: (v) =>
                  ref.read(settingsProvider.notifier).setProfile(agency: v),
            ),
          ),
          const Divider(),
          _SectionLabel('Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).toggleDarkMode(v),
          ),
          const Divider(),
          _SectionLabel('Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily digest & renewal alerts'),
            subtitle: Text(notif.isSupported
                ? 'Local reminders for renewals'
                : 'Not supported on this platform'),
            value: settings.notificationsEnabled && notif.isSupported,
            onChanged: notif.isSupported
                ? (v) async {
                    await ref
                        .read(settingsProvider.notifier)
                        .setNotifications(v);
                    if (!v) {
                      await notif.cancelAll();
                    } else {
                      await notif.requestPermissions();
                      final actions = ref.read(smartActionsProvider);
                      await notif.scheduleDailyDigest(
                        hour: settings.dailyDigestHour,
                        actionCount: actions.length,
                      );
                      await notif.scheduleRenewalReminders(
                          ref.read(clientListProvider));
                    }
                  }
                : null,
          ),
          ListTile(
            enabled: settings.notificationsEnabled && notif.isSupported,
            leading: const Icon(Icons.schedule),
            title: const Text('Daily digest time'),
            subtitle: Text(
                '${settings.dailyDigestHour.toString().padLeft(2, '0')}:00'),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime:
                    TimeOfDay(hour: settings.dailyDigestHour, minute: 0),
              );
              if (picked != null) {
                await ref
                    .read(settingsProvider.notifier)
                    .setDigestHour(picked.hour);
                final actions = ref.read(smartActionsProvider);
                await notif.scheduleDailyDigest(
                  hour: picked.hour,
                  actionCount: actions.length,
                );
              }
            },
          ),
          const Divider(),
          _SectionLabel('Data'),
          ListTile(
            leading: const Icon(Icons.dataset_outlined),
            title: const Text('Load sample data'),
            subtitle: const Text('Add 6 demo clients'),
            onTap: () =>
                ref.read(clientListProvider.notifier).loadSampleData(),
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Export clients (CSV)'),
            onTap: () => _exportCsv(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Import clients (CSV)'),
            onTap: () => _importCsv(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: const Text('Backup all data (JSON)'),
            subtitle: const Text('Includes clients + notes'),
            onTap: () => _backup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download_outlined),
            title: const Text('Restore from backup'),
            onTap: () => _restore(context, ref),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined,
                color: Colors.red.shade700),
            title: Text('Clear all clients',
                style: TextStyle(color: Colors.red.shade700)),
            onTap: () async {
              final ok = await _confirm(context,
                  title: 'Clear all clients?',
                  body: 'This removes every client from local storage.');
              if (ok) {
                await ref.read(clientListProvider.notifier).clearAll();
              }
            },
          ),
          const Divider(),
          _SectionLabel('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Insurance Agent Assistant'),
            subtitle: Text('v1.0.0 • Smart MVP with AI'),
          ),
        ],
      ),
    );
  }

  Future<void> _editText(
    BuildContext context, {
    required String title,
    required String initial,
    required Future<void> Function(String) onSave,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (v != null) await onSave(v);
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final clients = ref.read(clientListProvider);
    if (clients.isEmpty) {
      _toast(context, 'No clients to export');
      return;
    }
    final file = await ref.read(csvServiceProvider).exportClients(clients);
    await Share.shareXFiles([XFile(file.path)],
        text: 'Insurance clients export');
  }

  Future<void> _importCsv(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null || result.files.single.path == null) return;
    final text = await File(result.files.single.path!).readAsString();
    final imported = await ref.read(csvServiceProvider).importClients(text);
    final notifier = ref.read(clientListProvider.notifier);
    for (final c in imported) {
      await notifier.addOrUpdate(c);
    }
    _toast(context, 'Imported ${imported.length} client(s)');
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final clients = ref.read(clientListProvider);
    final repo = ref.read(noteRepositoryProvider);
    final allNotes = clients.expand((c) => repo.getForClient(c.id)).toList();
    final file = await ref.read(backupServiceProvider).exportToJson(
          BackupBundle(clients: clients, notes: allNotes),
        );
    await Share.shareXFiles([XFile(file.path)], text: 'Insurance backup');
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return;
    final text = await File(result.files.single.path!).readAsString();
    final bundle = await ref.read(backupServiceProvider).importFromJson(text);
    final cNotifier = ref.read(clientListProvider.notifier);
    for (final c in bundle.clients) {
      await cNotifier.addOrUpdate(c);
    }
    final noteRepo = ref.read(noteRepositoryProvider);
    for (final n in bundle.notes) {
      await noteRepo.add(n);
    }
    _toast(context,
        'Restored ${bundle.clients.length} client(s), ${bundle.notes.length} note(s)');
  }

  Future<bool> _confirm(BuildContext context,
      {required String title, required String body}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
