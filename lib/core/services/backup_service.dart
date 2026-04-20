import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/client.dart';
import '../../domain/entities/note_entry.dart';

class BackupBundle {
  final List<Client> clients;
  final List<NoteEntry> notes;
  const BackupBundle({required this.clients, required this.notes});
}

class BackupService {
  Future<File> exportToJson(BackupBundle bundle) async {
    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'clients': bundle.clients.map(_clientToJson).toList(),
      'notes': bundle.notes.map(_noteToJson).toList(),
    };
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/insurance_backup_$ts.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file;
  }

  Future<BackupBundle> importFromJson(String text) async {
    final obj = jsonDecode(text) as Map<String, dynamic>;
    final clients = (obj['clients'] as List? ?? [])
        .map((e) => _clientFromJson(e as Map<String, dynamic>))
        .toList();
    final notes = (obj['notes'] as List? ?? [])
        .map((e) => _noteFromJson(e as Map<String, dynamic>))
        .toList();
    return BackupBundle(clients: clients, notes: notes);
  }

  Map<String, dynamic> _clientToJson(Client c) => {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'email': c.email,
        'policyName': c.policyName,
        'premiumAmount': c.premiumAmount,
        'renewalDate': c.renewalDate.toIso8601String(),
        'createdAt': c.createdAt.toIso8601String(),
        'category': c.category.name,
        'notes': c.notes,
      };

  Client _clientFromJson(Map<String, dynamic> j) => Client(
        id: (j['id'] as String?) ?? const Uuid().v4(),
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        policyName: j['policyName'] as String? ?? '',
        premiumAmount: (j['premiumAmount'] as num?)?.toDouble() ?? 0,
        renewalDate:
            DateTime.tryParse(j['renewalDate'] as String? ?? '') ??
                DateTime.now(),
        createdAt:
            DateTime.tryParse(j['createdAt'] as String? ?? '') ??
                DateTime.now(),
        category: ClientCategoryX.fromName(j['category'] as String?),
        notes: j['notes'] as String?,
      );

  Map<String, dynamic> _noteToJson(NoteEntry n) => {
        'id': n.id,
        'clientId': n.clientId,
        'kind': n.kind.name,
        'text': n.text,
        'createdAt': n.createdAt.toIso8601String(),
      };

  NoteEntry _noteFromJson(Map<String, dynamic> j) => NoteEntry(
        id: (j['id'] as String?) ?? const Uuid().v4(),
        clientId: j['clientId'] as String? ?? '',
        kind: NoteKind.values.firstWhere(
          (k) => k.name == (j['kind'] as String?),
          orElse: () => NoteKind.generic,
        ),
        text: j['text'] as String? ?? '',
        createdAt:
            DateTime.tryParse(j['createdAt'] as String? ?? '') ??
                DateTime.now(),
      );
}
