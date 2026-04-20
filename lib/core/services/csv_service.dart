import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/client.dart';

class CsvService {
  static const _headers = [
    'id',
    'name',
    'phone',
    'email',
    'policyName',
    'premiumAmount',
    'renewalDate',
    'createdAt',
    'category',
    'notes',
  ];

  static final _dateFmt = DateFormat('yyyy-MM-dd');

  Future<File> exportClients(List<Client> clients) async {
    final rows = <List<dynamic>>[
      _headers,
      for (final c in clients)
        [
          c.id,
          c.name,
          c.phone,
          c.email,
          c.policyName,
          c.premiumAmount,
          _dateFmt.format(c.renewalDate),
          _dateFmt.format(c.createdAt),
          c.category.name,
          c.notes ?? '',
        ],
    ];
    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/clients_$ts.csv');
    await file.writeAsString(csv);
    return file;
  }

  Future<List<Client>> importClients(String csvText) async {
    final rows =
        const CsvToListConverter(eol: '\n').convert(csvText, shouldParseNumbers: false);
    if (rows.isEmpty) return [];
    final header = rows.first.map((e) => e.toString()).toList();
    final idxOf = <String, int>{
      for (var i = 0; i < header.length; i++) header[i]: i,
    };
    final uuid = const Uuid();
    final result = <Client>[];
    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      String pick(String k) {
        final i = idxOf[k];
        if (i == null || i >= row.length) return '';
        return row[i].toString();
      }

      final name = pick('name').trim();
      if (name.isEmpty) continue;
      final premium =
          double.tryParse(pick('premiumAmount').replaceAll(',', '')) ?? 0;
      final renewal =
          DateTime.tryParse(pick('renewalDate')) ?? DateTime.now();
      final created =
          DateTime.tryParse(pick('createdAt')) ?? DateTime.now();
      result.add(
        Client(
          id: pick('id').isEmpty ? uuid.v4() : pick('id'),
          name: name,
          phone: pick('phone'),
          email: pick('email'),
          policyName: pick('policyName'),
          premiumAmount: premium,
          renewalDate: renewal,
          createdAt: created,
          category: ClientCategoryX.fromName(pick('category')),
          notes: pick('notes').isEmpty ? null : pick('notes'),
        ),
      );
    }
    return result;
  }
}
