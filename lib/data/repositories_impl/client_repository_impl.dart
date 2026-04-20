import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/client_local_datasource.dart';
import '../models/client_model.dart';

class ClientRepositoryImpl implements ClientRepository {
  final ClientLocalDataSource _local;

  ClientRepositoryImpl(this._local);

  @override
  List<Client> getAll() => _local.getAll().map((m) => m.toEntity()).toList();

  @override
  Client? getById(String id) => _local.getById(id)?.toEntity();

  @override
  Future<void> upsert(Client client) =>
      _local.upsert(ClientModel.fromEntity(client));

  @override
  Future<void> delete(String id) => _local.delete(id);
}
