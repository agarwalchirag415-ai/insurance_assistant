import '../../domain/entities/note_entry.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_datasource.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource _local;
  NoteRepositoryImpl(this._local);

  @override
  List<NoteEntry> getForClient(String clientId) =>
      _local.getForClient(clientId).map((m) => m.toEntity()).toList();

  @override
  Future<void> add(NoteEntry note) =>
      _local.add(NoteModel.fromEntity(note));

  @override
  Future<void> remove(String id) => _local.delete(id);

  @override
  Future<void> removeForClient(String clientId) =>
      _local.deleteForClient(clientId);
}
