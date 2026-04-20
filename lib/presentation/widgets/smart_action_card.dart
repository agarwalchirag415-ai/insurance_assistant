import 'package:flutter/material.dart';

enum ActionUrgency { low, medium, high }

class SmartActionCard extends StatelessWidget {
  final String clientName;
  final String actionType;
  final String subtitle;
  final ActionUrgency urgency;
  final VoidCallback? onTap;

  const SmartActionCard({
    super.key,
    required this.clientName,
    required this.actionType,
    required this.subtitle,
    required this.urgency,
    this.onTap,
  });

  Color _urgencyColor() {
    switch (urgency) {
      case ActionUrgency.high:
        return const Color(0xFFDC2626);
      case ActionUrgency.medium:
        return const Color(0xFFF59E0B);
      case ActionUrgency.low:
        return const Color(0xFF059669);
    }
  }

  String _urgencyLabel() {
    switch (urgency) {
      case ActionUrgency.high:
        return 'HIGH';
      case ActionUrgency.medium:
        return 'MED';
      case ActionUrgency.low:
        return 'LOW';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _urgencyColor();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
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
                            actionType,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _urgencyLabel(),
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$clientName • $subtitle',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
