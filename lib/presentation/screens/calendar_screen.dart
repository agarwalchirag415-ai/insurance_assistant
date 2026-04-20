import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/client.dart';
import '../providers/client_provider.dart';
import 'client_detail_screen.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;
  CalendarFormat _format = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final clients = ref.watch(clientListProvider);
    final byDate = <DateTime, List<Client>>{};
    for (final c in clients) {
      final key =
          DateTime(c.renewalDate.year, c.renewalDate.month, c.renewalDate.day);
      byDate.putIfAbsent(key, () => []).add(c);
    }
    final selectedKey = _selected == null
        ? null
        : DateTime(_selected!.year, _selected!.month, _selected!.day);
    final selectedList = selectedKey == null ? <Client>[] : (byDate[selectedKey] ?? []);

    return Scaffold(
      appBar: AppBar(title: const Text('Renewal Calendar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar<Client>(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365 * 3)),
                focusedDay: _focused,
                selectedDayPredicate: (d) =>
                    _selected != null && isSameDay(d, _selected),
                calendarFormat: _format,
                eventLoader: (day) {
                  final key = DateTime(day.year, day.month, day.day);
                  return byDate[key] ?? [];
                },
                onDaySelected: (sel, foc) =>
                    setState(() {
                  _selected = sel;
                  _focused = foc;
                }),
                onFormatChanged: (f) => setState(() => _format = f),
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selected == null)
            _PlaceholderCard(
              text: 'Tap a date to see renewals scheduled.',
            )
          else if (selectedList.isEmpty)
            _PlaceholderCard(
              text:
                  'No renewals on ${DateFormat('dd MMM yyyy').format(_selected!)}.',
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Text(
                '${selectedList.length} renewal(s) on ${DateFormat('dd MMM yyyy').format(_selected!)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            for (final c in selectedList) _RenewalTile(client: c),
          ],
        ],
      ),
    );
  }
}

class _PlaceholderCard extends StatelessWidget {
  final String text;
  const _PlaceholderCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(Icons.event_note, color: Colors.grey.shade500),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text, style: TextStyle(color: Colors.grey.shade700))),
          ],
        ),
      ),
    );
  }
}

class _RenewalTile extends StatelessWidget {
  final Client client;
  const _RenewalTile({required this.client});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withOpacity(0.12),
          child: Text(
            client.name.isEmpty ? '?' : client.name[0].toUpperCase(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(client.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${client.policyName} • ${money.format(client.premiumAmount)}',
          style: const TextStyle(fontSize: 12.5),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClientDetailScreen(client: client),
          ),
        ),
      ),
    );
  }
}
