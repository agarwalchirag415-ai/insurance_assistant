import '../entities/note_entry.dart';

abstract class NoteRepository {
  List<NoteEntry> getForClient(String clientId);
  Future<void> add(NoteEntry note);
  Future<void> remove(String id);
  Future<void> removeForClient(String clientId);
}
