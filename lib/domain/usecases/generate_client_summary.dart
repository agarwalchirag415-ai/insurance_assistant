import 'package:intl/intl.dart';

import '../entities/client.dart';
import '../entities/note_entry.dart';

class GenerateClientSummary {
  String call(Client client, List<NoteEntry> notes) {
    final dateFmt = DateFormat('dd MMM yyyy');
    final money = NumberFormat.currency(
        locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final daysToRenewal = client.daysUntilRenewal;
    final tenure = DateTime.now().difference(client.createdAt).inDays;

    final lifecycle = client.isOverdue
        ? 'currently OVERDUE on renewal by ${daysToRenewal.abs()} day(s)'
        : daysToRenewal == 0
            ? 'has a renewal due TODAY'
            : daysToRenewal <= 7
                ? 'has an upcoming renewal in $daysToRenewal day(s)'
                : 'has a renewal scheduled on ${dateFmt.format(client.renewalDate)}';

    final value = client.isHighValue
        ? 'High-value client (${money.format(client.premiumAmount)} premium)'
        : 'Standard premium of ${money.format(client.premiumAmount)}';

    final tenureStr = tenure < 30
        ? 'recently onboarded ($tenure day(s) ago)'
        : 'on the books for ${(tenure / 30).floor()} month(s)';

    final touchpoints = notes.length;
    final lastInteraction = notes.isEmpty
        ? 'No interactions logged yet — consider an introductory call.'
        : 'Last interaction: ${_friendlyAgo(notes.first.createdAt)} '
            '(${notes.first.kind.label}).';

    final callCount = notes.where((n) => n.kind == NoteKind.call).length;
    final paid = notes.where((n) => n.kind == NoteKind.payment).length;

    final recommendation = client.isOverdue
        ? '➡ Recommended action: call immediately and offer a payment link.'
        : daysToRenewal <= 7
            ? '➡ Recommended action: send a renewal reminder today.'
            : client.isHighValue
                ? '➡ Recommended action: schedule a quarterly check-in.'
                : '➡ Recommended action: keep on regular cadence.';

    return '${client.name} (${client.policyName} • ${client.category.label})\n'
        '— $value, $tenureStr.\n'
        '— Currently $lifecycle.\n'
        '— $touchpoints touchpoint(s) logged '
        '($callCount call, $paid payment).\n'
        '— $lastInteraction\n\n'
        '$recommendation';
  }

  String _friendlyAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()} month(s) ago';
    if (diff.inDays > 0) return '${diff.inDays} day(s) ago';
    if (diff.inHours > 0) return '${diff.inHours} hour(s) ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} min ago';
    return 'just now';
  }
}
