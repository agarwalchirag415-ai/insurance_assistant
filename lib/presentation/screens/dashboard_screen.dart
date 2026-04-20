import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/client.dart';
import '../../domain/entities/smart_action.dart';
import '../providers/client_provider.dart';
import '../widgets/insight_tile.dart';
import '../widgets/smart_action_card.dart';
import '../widgets/stat_card.dart';
import 'client_detail_screen.dart';
import 'client_form_screen.dart';
import 'reminder_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientListProvider);
    final upcoming = ref.watch(upcomingClientsProvider);
    final overdue = ref.watch(overdueClientsProvider);
    final actions = ref.watch(smartActionsProvider);
    final totalPremium = ref.watch(totalPremiumProvider);
    final atRisk = ref.watch(premiumAtRiskProvider);
    final weekly = ref.watch(weeklyRenewalsProvider);
    final recent = ref.watch(recentClientsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ClientFormScreen()),
        ),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Client'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(clientListProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _GreetingCard(
              greeting: _greeting(),
              actionCount: actions.length,
              clientCount: clients.length,
            ),
            const SizedBox(height: 20),
            const _SectionHeader(
              title: 'Overview',
              subtitle: 'Today at a glance',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.groups_2_outlined,
                    label: 'Clients',
                    value: clients.length.toString(),
                    color: const Color(0xFF1565C0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.event_available_outlined,
                    label: 'Upcoming',
                    value: upcoming.length.toString(),
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    icon: Icons.warning_amber_rounded,
                    label: 'Overdue',
                    value: overdue.length.toString(),
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InsightTile(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Total Premium Under Management',
              value: _money(totalPremium),
              color: const Color(0xFF1565C0),
              hint: clients.isEmpty
                  ? null
                  : 'Across ${clients.length} client(s)',
            ),
            const SizedBox(height: 10),
            InsightTile(
              icon: Icons.trending_down_rounded,
              label: 'Premium at Risk',
              value: _money(atRisk),
              color: atRisk > 0
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF059669),
              hint: atRisk > 0
                  ? 'Renewals overdue or due in 7 days'
                  : 'No renewals at risk this week',
            ),
            const SizedBox(height: 24),
            _SectionHeader(
              title: 'Smart Action Feed',
              subtitle: actions.isEmpty
                  ? 'AI-prioritised tasks for today'
                  : '${actions.length} task(s) recommended',
              trailing: _AiBadge(),
            ),
            const SizedBox(height: 12),
            if (clients.isEmpty)
              _EmptyDashboardCard(
                onLoadSample: () =>
                    ref.read(clientListProvider.notifier).loadSampleData(),
                onAdd: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const ClientFormScreen()),
                ),
              )
            else if (actions.isEmpty)
              const _InfoCard(
                icon: Icons.check_circle_outline,
                tint: Color(0xFF059669),
                text: 'All caught up! No pending actions today.',
              )
            else
              _ActionFeed(actions: actions),
            if (weekly.isNotEmpty) ...[
              const SizedBox(height: 24),
              const _SectionHeader(
                title: 'This Week',
                subtitle: 'Renewals in the next 7 days',
              ),
              const SizedBox(height: 12),
              _WeeklyTimeline(clients: weekly),
            ],
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Recently Added',
                subtitle: '${recent.length} latest client(s)',
                trailing: const SizedBox.shrink(),
              ),
              const SizedBox(height: 8),
              for (final c in recent) ...[
                _RecentClientTile(client: c),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 12),
            const _TipCard(),
          ],
        ),
      ),
    );
  }

  static String _money(double v) =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)
          .format(v);
}

class _GreetingCard extends StatelessWidget {
  final String greeting;
  final int actionCount;
  final int clientCount;

  const _GreetingCard({
    required this.greeting,
    required this.actionCount,
    required this.clientCount,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateFormat('EEEE, dd MMM').format(DateTime.now());
    final summary = clientCount == 0
        ? 'Add your first client to start tracking renewals.'
        : actionCount == 0
            ? 'You have no urgent actions today. Great work!'
            : 'You have $actionCount priority action(s) lined up today.';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            scheme.primary.withOpacity(0.78),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                greeting,
                style: TextStyle(
                  color: scheme.onPrimary.withOpacity(0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(Icons.wb_sunny_outlined,
                  color: scheme.onPrimary.withOpacity(0.85), size: 18),
              const SizedBox(width: 6),
              Text(
                today,
                style: TextStyle(
                  color: scheme.onPrimary.withOpacity(0.85),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Insurance Agent',
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: TextStyle(
              color: scheme.onPrimary.withOpacity(0.92),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 12.5, color: Colors.grey.shade600)),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _AiBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 12, color: Color(0xFF1565C0)),
          SizedBox(width: 4),
          Text(
            'AI',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1565C0),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionFeed extends StatelessWidget {
  final List<SmartAction> actions;
  const _ActionFeed({required this.actions});

  ActionUrgency _toUiUrgency(SmartActionUrgency u) {
    switch (u) {
      case SmartActionUrgency.high:
        return ActionUrgency.high;
      case SmartActionUrgency.medium:
        return ActionUrgency.medium;
      case SmartActionUrgency.low:
        return ActionUrgency.low;
    }
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return Column(
      children: [
        for (final a in actions) ...[
          SmartActionCard(
            clientName: a.client.name,
            actionType: a.title,
            subtitle:
                '${a.client.policyName} • ${money.format(a.client.premiumAmount)}',
            urgency: _toUiUrgency(a.urgency),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReminderScreen(client: a.client),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _WeeklyTimeline extends StatelessWidget {
  final List<Client> clients;
  const _WeeklyTimeline({required this.clients});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('EEE, dd MMM');
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (int i = 0; i < clients.length; i++) ...[
              ListTile(
                dense: true,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat('dd').format(clients[i].renewalDate),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                        Text(
                          DateFormat('MMM')
                              .format(clients[i].renewalDate)
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                title: Text(
                  clients[i].name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
                subtitle: Text(
                  '${clients[i].policyName} • ${dateFmt.format(clients[i].renewalDate)}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  clients[i].daysUntilRenewal == 0
                      ? 'Today'
                      : 'in ${clients[i].daysUntilRenewal}d',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB45309),
                  ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReminderScreen(client: clients[i]),
                  ),
                ),
              ),
              if (i != clients.length - 1)
                const Divider(height: 1, indent: 72, endIndent: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecentClientTile extends StatelessWidget {
  final Client client;
  const _RecentClientTile({required this.client});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary.withOpacity(0.12),
          child: Text(
            client.name.isEmpty ? '?' : client.name[0].toUpperCase(),
            style: TextStyle(
              color: scheme.primary,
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

class _EmptyDashboardCard extends StatelessWidget {
  final VoidCallback onLoadSample;
  final VoidCallback onAdd;

  const _EmptyDashboardCard({required this.onLoadSample, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome,
                      color: Color(0xFF1565C0)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'No clients yet',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Add your first client to populate the dashboard with smart actions, '
              'renewal timelines, and AI-generated reminder messages.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onLoadSample,
                    icon: const Icon(Icons.dataset_outlined),
                    label: const Text('Load sample data'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Add client'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color tint;
  const _InfoCard(
      {required this.icon, required this.text, required this.tint});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: tint),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: TextStyle(color: Colors.grey.shade700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  static const _tips = [
    'Tap any Smart Action to generate an AI reminder message instantly.',
    'High-value clients (₹50k+) are auto-flagged for proactive engagement.',
    'Pull down to refresh — renewal countdowns update with the current date.',
    'Switch tones (Friendly / Professional / Urgent) to match your client.',
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[DateTime.now().day % _tips.length];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF1565C0).withOpacity(0.06),
        border:
            Border.all(color: const Color(0xFF1565C0).withOpacity(0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFF1565C0)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tip: $tip',
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
