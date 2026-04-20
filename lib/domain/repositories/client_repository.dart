import '../entities/client.dart';

abstract class ClientRepository {
  List<Client> getAll();
  Client? getById(String id);
  Future<void> upsert(Client client);
  Future<void> delete(String id);
}
