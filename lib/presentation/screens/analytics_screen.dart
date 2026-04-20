import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/client.dart';
import '../providers/client_provider.dart';
import '../widgets/insight_tile.dart';
import 'client_detail_screen.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientListProvider);
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final compact = NumberFormat.compactCurrency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final byCategory = <ClientCategory, double>{};
    for (final c in clients) {
      byCategory[c.category] =
          (byCategory[c.category] ?? 0) + c.premiumAmount;
    }

    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month + i));
    final monthlyForecast = <double>[];
    for (final m in months) {
      final total = clients
          .where((c) =>
              c.renewalDate.year == m.year && c.renewalDate.month == m.month)
          .fold<double>(0, (s, c) => s + c.premiumAmount);
      monthlyForecast.add(total);
    }

    final topClients = [...clients]
      ..sort((a, b) => b.premiumAmount.compareTo(a.premiumAmount));
    final top5 = topClients.take(5).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: clients.isEmpty
          ? const _Empty()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InsightTile(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Total premium',
                        value: compact.format(
                            clients.fold<double>(0, (s, c) => s + c.premiumAmount)),
                        color: const Color(0xFF1565C0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InsightTile(
                        icon: Icons.star_outline,
                        label: 'High-value clients',
                        value:
                            clients.where((c) => c.isHighValue).length.toString(),
                        color: const Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InsightTile(
                        icon: Icons.warning_amber_rounded,
                        label: 'Overdue value',
                        value: compact.format(clients
                            .where((c) => c.isOverdue)
                            .fold<double>(0, (s, c) => s + c.premiumAmount)),
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _SectionTitle('Revenue forecast — next 6 months'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          gridData: const FlGridData(show: true, drawVerticalLine: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 44,
                                getTitlesWidget: (v, _) => Text(
                                  compact.format(v),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (v, _) {
                                  final i = v.toInt();
                                  if (i < 0 || i >= months.length) return const SizedBox.shrink();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      DateFormat('MMM').format(months[i]),
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: [
                            for (var i = 0; i < monthlyForecast.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: monthlyForecast[i],
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    width: 18,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle('Premium by category'),
                const SizedBox(height: 8),
                if (byCategory.isEmpty)
                  const _Placeholder('No category data yet.')
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 180,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 36,
                                sections: [
                                  for (final e in byCategory.entries)
                                    PieChartSectionData(
                                      color: _categoryColor(e.key),
                                      value: e.value,
                                      title:
                                          '${(e.value / byCategory.values.reduce((a, b) => a + b) * 100).toStringAsFixed(0)}%',
                                      titleStyle: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                      radius: 56,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              for (final e in byCategory.entries)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: _categoryColor(e.key),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${e.key.label} • ${money.format(e.value)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                _SectionTitle('Top clients by premium'),
                const SizedBox(height: 8),
                for (var i = 0; i < top5.length; i++)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF7C3AED).withOpacity(0.12),
                        child: Text(
                          '#${i + 1}',
                          style: const TextStyle(
                              color: Color(0xFF7C3AED),
                              fontWeight: FontWeight.w700,
                              fontSize: 12),
                        ),
                      ),
                      title: Text(top5[i].name,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${top5[i].policyName} • ${top5[i].category.label}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      trailing: Text(
                        money.format(top5[i].premiumAmount),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ClientDetailScreen(client: top5[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  static const _palette = [
    Color(0xFF1565C0),
    Color(0xFFF59E0B),
    Color(0xFFDC2626),
    Color(0xFF059669),
    Color(0xFF7C3AED),
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF64748B),
  ];

  Color _categoryColor(ClientCategory c) =>
      _palette[c.index % _palette.length];
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String text;
  const _Placeholder(this.text);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(text, style: TextStyle(color: Colors.grey.shade700)),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insights, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No data to chart yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Add clients to see insights here.',
                style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
