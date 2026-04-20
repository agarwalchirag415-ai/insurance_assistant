import 'package:hive/hive.dart';

import '../models/note_model.dart';

class NoteLocalDataSource {
  static const String boxName = 'notes';

  final Box<NoteModel> _box;
  NoteLocalDataSource(this._box);

  List<NoteModel> getForClient(String clientId) =>
      _box.values.where((n) => n.clientId == clientId).toList();

  Future<void> add(NoteModel note) => _box.put(note.id, note);

  Future<void> delete(String id) => _box.delete(id);

  Future<void> deleteForClient(String clientId) async {
    final ids = _box.values
        .where((n) => n.clientId == clientId)
        .map((n) => n.id)
        .toList();
    await _box.deleteAll(ids);
  }
}
