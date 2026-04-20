import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/client.dart';
import '../../domain/entities/note_entry.dart';
import '../providers/client_provider.dart';
import '../providers/note_provider.dart';
import '../widgets/action_buttons_row.dart';
import 'client_form_screen.dart';
import 'reminder_screen.dart';

class ClientDetailScreen extends ConsumerWidget {
  final Client client;
  const ClientDetailScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(clientListProvider).firstWhere(
          (c) => c.id == client.id,
          orElse: () => client,
        );
    final notes = ref.watch(notesForClientProvider(live.id));
    final summary = ref.watch(clientSummaryProvider(live));
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final dateFmt = DateFormat('dd MMM yyyy');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(live.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ClientFormScreen(existing: live),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: scheme.primary.withOpacity(0.12),
                        child: Text(
                          live.name.isEmpty ? '?' : live.name[0].toUpperCase(),
                          style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(live.name,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700)),
                            Text(
                              '${live.policyName} • ${live.category.label}',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ActionButtonsRow(client: live),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _kv('Phone', live.phone.isEmpty ? '—' : live.phone),
                  _kv('Email', live.email.isEmpty ? '—' : live.email),
                  _kv('Premium', money.format(live.premiumAmount)),
                  _kv('Renewal', dateFmt.format(live.renewalDate)),
                  _kv('Added', dateFmt.format(live.createdAt)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            icon: Icons.auto_awesome,
            title: 'AI Summary',
            trailing: TextButton.icon(
              icon: const Icon(Icons.message_outlined),
              label: const Text('Reminder'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReminderScreen(client: live),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                summary,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _Section(
            icon: Icons.history,
            title: 'Interaction Timeline',
            trailing: FilledButton.tonalIcon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Log'),
              onPressed: () => _addNote(context, ref, live.id),
            ),
          ),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.bubble_chart_outlined,
                        color: Colors.grey.shade500),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No interactions logged yet. Tap “Log” to add a call, meeting, or note.',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final n in notes)
              _NoteTile(
                note: n,
                onDelete: () => ref
                    .read(notesForClientProvider(live.id).notifier)
                    .remove(n.id),
              ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              child: Text(k,
                  style: TextStyle(
                      fontSize: 12.5, color: Colors.grey.shade600)),
            ),
            Expanded(
              child: Text(v,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      );

  Future<void> _addNote(
      BuildContext context, WidgetRef ref, String clientId) async {
    final ctrl = TextEditingController();
    NoteKind kind = NoteKind.call;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (ctx, set) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Log interaction',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final k in NoteKind.values)
                      ChoiceChip(
                        label: Text(k.label),
                        selected: kind == k,
                        onSelected: (_) => set(() => kind = k),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  maxLines: 4,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Discussed renewal, will pay by Friday...',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel')),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await ref
          .read(notesForClientProvider(clientId).notifier)
          .add(kind, ctrl.text);
    }
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  const _Section({required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text(title,
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _NoteTile extends StatelessWidget {
  final NoteEntry note;
  final VoidCallback onDelete;
  const _NoteTile({required this.note, required this.onDelete});

  IconData _iconFor(NoteKind k) {
    switch (k) {
      case NoteKind.call:
        return Icons.call;
      case NoteKind.meeting:
        return Icons.event;
      case NoteKind.message:
        return Icons.chat_bubble_outline;
      case NoteKind.payment:
        return Icons.payments_outlined;
      case NoteKind.generic:
        return Icons.note_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withOpacity(0.12),
          child: Icon(_iconFor(note.kind),
              size: 18, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(note.text,
            style: const TextStyle(fontSize: 13.5, height: 1.4)),
        subtitle: Text(
          '${note.kind.label} • ${DateFormat('dd MMM, hh:mm a').format(note.createdAt)}',
          style: const TextStyle(fontSize: 11.5),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, size: 20),
          color: Colors.red.shade400,
          onPressed: onDelete,
        ),
      ),
    );
  }
}
