import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/client.dart';
import '../../domain/usecases/generate_reminder_message.dart';
import '../providers/client_provider.dart';
import '../widgets/action_buttons_row.dart';

class ReminderScreen extends ConsumerStatefulWidget {
  final Client client;

  const ReminderScreen({super.key, required this.client});

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  ReminderTone _tone = ReminderTone.professional;
  ReminderLanguage _lang = ReminderLanguage.english;
  late String _message;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _message = _build();
  }

  String _build() {
    final usecase = ref.read(generateReminderProvider);
    return usecase(
      ReminderInput(
        clientName: widget.client.name,
        policyName: widget.client.policyName,
        renewalDate: widget.client.renewalDate,
        premiumAmount: widget.client.premiumAmount,
        tone: _tone,
        language: _lang,
      ),
    );
  }

  Future<void> _regenerate({ReminderTone? tone, ReminderLanguage? lang}) async {
    setState(() {
      if (tone != null) _tone = tone;
      if (lang != null) _lang = lang;
      _isGenerating = true;
    });
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      _message = _build();
      _isGenerating = false;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _share() async {
    await Share.share(_message,
        subject: 'Renewal reminder – ${widget.client.policyName}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Reminder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share',
            onPressed: _isGenerating ? null : _share,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.auto_awesome, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reminder for ${widget.client.name}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      widget.client.policyName,
                      style: TextStyle(
                          fontSize: 12.5, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Tone',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final t in ReminderTone.values)
                ChoiceChip(
                  label: Text(_toneLabel(t)),
                  selected: _tone == t,
                  onSelected: _isGenerating
                      ? null
                      : (_) => _regenerate(tone: t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Language',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final l in ReminderLanguage.values)
                ChoiceChip(
                  label: Text(l.label),
                  selected: _lang == l,
                  onSelected: _isGenerating
                      ? null
                      : (_) => _regenerate(lang: l),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _isGenerating
                  ? const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : SelectableText(
                      _message,
                      style: const TextStyle(fontSize: 14, height: 1.45),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _isGenerating ? null : () => _regenerate(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Regenerate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isGenerating ? null : _copy,
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Copy'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Send via',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ActionButtonsRow(
                client: widget.client,
                prefilledMessage: _message,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Generated by on-device mock AI',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _toneLabel(ReminderTone t) {
    switch (t) {
      case ReminderTone.friendly:
        return 'Friendly';
      case ReminderTone.professional:
        return 'Professional';
      case ReminderTone.urgent:
        return 'Urgent';
    }
  }
}
