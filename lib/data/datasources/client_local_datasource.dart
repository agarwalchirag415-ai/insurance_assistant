import 'package:hive/hive.dart';

import '../models/client_model.dart';

class ClientLocalDataSource {
  static const String boxName = 'clients';

  final Box<ClientModel> _box;

  ClientLocalDataSource(this._box);

  List<ClientModel> getAll() => _box.values.toList();

  Future<void> upsert(ClientModel model) async {
    await _box.put(model.id, model);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  ClientModel? getById(String id) => _box.get(id);
}
