import '../entities/client.dart';
import '../entities/smart_action.dart';

class GetSmartActions {
  static const double highValueThreshold = 50000;

  List<SmartAction> call(List<Client> clients) {
    final actions = <SmartAction>[];

    for (final c in clients) {
      final days = c.daysUntilRenewal;

      if (c.isOverdue) {
        final overdueBy = days.abs();
        actions.add(
          SmartAction(
            client: c,
            type: SmartActionType.overdue,
            urgency: SmartActionUrgency.high,
            title: 'Follow up with ${c.name} (Overdue $overdueBy day(s))',
            reason: 'Premium of ₹${c.premiumAmount.toStringAsFixed(0)} '
                'is overdue. Reach out immediately.',
            priorityScore: 1000 + overdueBy,
          ),
        );
        continue;
      }

      if (c.isUpcoming) {
        final urgency = days <= 2
            ? SmartActionUrgency.high
            : (days <= 5 ? SmartActionUrgency.medium : SmartActionUrgency.low);
        final when = days == 0 ? 'today' : 'in $days day(s)';
        actions.add(
          SmartAction(
            client: c,
            type: SmartActionType.renewalDue,
            urgency: urgency,
            title: 'Call ${c.name} (Renewal $when)',
            reason: '${c.policyName} renewal is approaching. Confirm renewal.',
            priorityScore: 500 - days * 10,
          ),
        );
        continue;
      }

      if (c.premiumAmount >= highValueThreshold && days <= 30) {
        actions.add(
          SmartAction(
            client: c,
            type: SmartActionType.highValue,
            urgency: SmartActionUrgency.medium,
            title: 'High value client – ${c.name}',
            reason: 'Premium ₹${c.premiumAmount.toStringAsFixed(0)}. '
                'Engage proactively before renewal in $days day(s).',
            priorityScore: 100 + (c.premiumAmount / 1000).round(),
          ),
        );
      }
    }

    actions.sort((a, b) => b.priorityScore.compareTo(a.priorityScore));
    return actions;
  }
}
