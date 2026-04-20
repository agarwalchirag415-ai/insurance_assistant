import 'client.dart';

enum SmartActionType { overdue, renewalDue, highValue }

enum SmartActionUrgency { low, medium, high }

class SmartAction {
  final Client client;
  final SmartActionType type;
  final SmartActionUrgency urgency;
  final String title;
  final String reason;
  final int priorityScore;

  const SmartAction({
    required this.client,
    required this.type,
    required this.urgency,
    required this.title,
    required this.reason,
    required this.priorityScore,
  });
}
