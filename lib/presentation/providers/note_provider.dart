import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/note_local_datasource.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories_impl/note_repository_impl.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/note_entry.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/generate_client_summary.dart';

final noteBoxProvider = Provider<Box<NoteModel>>((ref) {
  throw UnimplementedError('Override in main()');
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(NoteLocalDataSource(ref.watch(noteBoxProvider)));
});

final notesForClientProvider =
    StateNotifierProvider.family<ClientNotesNotifier, List<NoteEntry>, String>(
        (ref, clientId) {
  return ClientNotesNotifier(ref.watch(noteRepositoryProvider), clientId);
});

class ClientNotesNotifier extends StateNotifier<List<NoteEntry>> {
  final NoteRepository _repo;
  final String _clientId;

  ClientNotesNotifier(this._repo, this._clientId) : super(const []) {
    _load();
  }

  void _load() {
    final list = _repo.getForClient(_clientId)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = list;
  }

  Future<void> add(NoteKind kind, String text) async {
    if (text.trim().isEmpty) return;
    await _repo.add(
      NoteEntry(
        id: const Uuid().v4(),
        clientId: _clientId,
        kind: kind,
        text: text.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _load();
  }

  Future<void> remove(String id) async {
    await _repo.remove(id);
    _load();
  }
}

final generateSummaryProvider =
    Provider<GenerateClientSummary>((_) => GenerateClientSummary());

final clientSummaryProvider =
    Provider.family<String, Client>((ref, client) {
  final notes = ref.watch(notesForClientProvider(client.id));
  return ref.watch(generateSummaryProvider)(client, notes);
});
