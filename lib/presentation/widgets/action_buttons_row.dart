import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/client.dart';
import '../providers/settings_provider.dart';

class ActionButtonsRow extends ConsumerWidget {
  final Client client;
  final String? prefilledMessage;

  const ActionButtonsRow({
    super.key,
    required this.client,
    this.prefilledMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final launcher = ref.watch(launchServiceProvider);
    final hasPhone = client.phone.trim().isNotEmpty;
    final hasEmail = client.email.trim().isNotEmpty;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionIcon(
          icon: Icons.call,
          label: 'Call',
          color: const Color(0xFF059669),
          enabled: hasPhone,
          onTap: () => launcher.call(client.phone),
        ),
        _ActionIcon(
          icon: Icons.chat_bubble_outline,
          label: 'WhatsApp',
          color: const Color(0xFF25D366),
          enabled: hasPhone,
          onTap: () =>
              launcher.whatsapp(client.phone, message: prefilledMessage),
        ),
        _ActionIcon(
          icon: Icons.sms_outlined,
          label: 'SMS',
          color: const Color(0xFF1565C0),
          enabled: hasPhone,
          onTap: () => launcher.sms(client.phone, body: prefilledMessage),
        ),
        _ActionIcon(
          icon: Icons.email_outlined,
          label: 'Email',
          color: const Color(0xFFEA580C),
          enabled: hasEmail,
          onTap: () => launcher.email(
            client.email,
            subject: 'Regarding your ${client.policyName} policy',
            body: prefilledMessage,
          ),
        ),
      ],
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = enabled ? color : Colors.grey;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: c, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: c,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
