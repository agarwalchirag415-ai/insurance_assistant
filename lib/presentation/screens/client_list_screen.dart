import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/client.dart';
import '../providers/client_provider.dart';
import 'client_detail_screen.dart';
import 'client_form_screen.dart';
import 'reminder_screen.dart';

enum ClientFilter { all, upcoming, overdue, highValue }

extension ClientFilterX on ClientFilter {
  String get label {
    switch (this) {
      case ClientFilter.all:
        return 'All';
      case ClientFilter.upcoming:
        return 'Upcoming';
      case ClientFilter.overdue:
        return 'Overdue';
      case ClientFilter.highValue:
        return 'High value';
    }
  }
}

enum ClientSort { renewalAsc, premiumDesc, nameAsc, recent }

extension ClientSortX on ClientSort {
  String get label {
    switch (this) {
      case ClientSort.renewalAsc:
        return 'Renewal soonest';
      case ClientSort.premiumDesc:
        return 'Premium high → low';
      case ClientSort.nameAsc:
        return 'Name A → Z';
      case ClientSort.recent:
        return 'Recently added';
    }
  }
}

class ClientListScreen extends ConsumerStatefulWidget {
  const ClientListScreen({super.key});

  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  String _query = '';
  ClientFilter _filter = ClientFilter.all;
  ClientSort _sort = ClientSort.renewalAsc;
  ClientCategory? _category;

  List<Client> _apply(List<Client> all) {
    final q = _query.trim().toLowerCase();
    final filtered = all.where((c) {
      if (q.isNotEmpty) {
        final hay = '${c.name} ${c.policyName} ${c.phone} ${c.email}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      if (_category != null && c.category != _category) return false;
      switch (_filter) {
        case ClientFilter.all:
          return true;
        case ClientFilter.upcoming:
          return c.isUpcoming;
        case ClientFilter.overdue:
          return c.isOverdue;
        case ClientFilter.highValue:
          return c.isHighValue;
      }
    }).toList();

    switch (_sort) {
      case ClientSort.renewalAsc:
        filtered.sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
        break;
      case ClientSort.premiumDesc:
        filtered.sort((a, b) => b.premiumAmount.compareTo(a.premiumAmount));
        break;
      case ClientSort.nameAsc:
        filtered.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case ClientSort.recent:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(clientListProvider);
    final list = _apply(all);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          PopupMenuButton<ClientSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => [
              for (final s in ClientSort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ClientFormScreen()),
        ),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Client'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name, policy, phone, email',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final f in ClientFilter.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
                const VerticalDivider(width: 16, indent: 8, endIndent: 8),
                for (final c in ClientCategory.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (sel) =>
                          setState(() => _category = sel ? c : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? _EmptyState(
                    isFiltered: all.isNotEmpty,
                    onClear: () => setState(() {
                      _query = '';
                      _filter = ClientFilter.all;
                      _category = null;
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) =>
                        _ClientTile(client: list[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ClientTile extends StatelessWidget {
  final Client client;
  const _ClientTile({required this.client});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMM yyyy');
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    Color? badgeColor;
    String? badgeText;
    if (client.isOverdue) {
      badgeColor = const Color(0xFFDC2626);
      badgeText = 'OVERDUE';
    } else if (client.isUpcoming) {
      badgeColor = const Color(0xFFF59E0B);
      badgeText = client.daysUntilRenewal == 0
          ? 'TODAY'
          : 'IN ${client.daysUntilRenewal}D';
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClientDetailScreen(client: client),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            client.name,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (badgeText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeColor!.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 10,
                                color: badgeColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${client.policyName} • ${client.category.label} • ${money.format(client.premiumAmount)}',
                      style: TextStyle(
                          fontSize: 12.5, color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Renewal: ${dateFmt.format(client.renewalDate)}',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.auto_awesome_outlined),
                tooltip: 'AI reminder',
                color: Theme.of(context).colorScheme.primary,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReminderScreen(client: client),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onClear;
  const _EmptyState({required this.isFiltered, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_2_outlined,
                size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              isFiltered ? 'No matches' : 'No clients yet',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              isFiltered
                  ? 'Try adjusting your filters or search.'
                  : 'Tap “Add Client” to start tracking renewals.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            if (isFiltered) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.clear),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
