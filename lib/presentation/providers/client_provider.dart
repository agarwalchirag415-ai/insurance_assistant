import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/client_local_datasource.dart';
import '../../data/models/client_model.dart';
import '../../data/repositories_impl/client_repository_impl.dart';
import '../../domain/entities/client.dart';
import '../../domain/entities/smart_action.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/usecases/generate_reminder_message.dart';
import '../../domain/usecases/get_smart_actions.dart';

final clientBoxProvider = Provider<Box<ClientModel>>((ref) {
  throw UnimplementedError('clientBoxProvider must be overridden in main()');
});

final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  final box = ref.watch(clientBoxProvider);
  return ClientRepositoryImpl(ClientLocalDataSource(box));
});

final uuidProvider = Provider<Uuid>((_) => const Uuid());

class ClientListNotifier extends StateNotifier<List<Client>> {
  final ClientRepository _repo;

  ClientListNotifier(this._repo) : super(const []) {
    _load();
  }

  void _load() {
    final list = _repo.getAll()
      ..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
    state = list;
  }

  Future<void> addOrUpdate(Client client) async {
    await _repo.upsert(client);
    _load();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    _load();
  }

  void refresh() => _load();

  Future<void> loadSampleData() async {
    final uuid = const Uuid();
    final now = DateTime.now();
    DateTime d(int offsetDays) =>
        DateTime(now.year, now.month, now.day).add(Duration(days: offsetDays));

    final samples = <Client>[
      Client(
        id: uuid.v4(),
        name: 'Raj Sharma',
        phone: '+91 98200 12345',
        email: 'raj.sharma@example.com',
        policyName: 'Health Shield Plus',
        premiumAmount: 24000,
        renewalDate: d(2),
        createdAt: now,
      ),
      Client(
        id: uuid.v4(),
        name: 'Amit Patel',
        phone: '+91 98765 43210',
        email: 'amit.patel@example.com',
        policyName: 'Motor Secure',
        premiumAmount: 8500,
        renewalDate: d(-3),
        createdAt: now,
      ),
      Client(
        id: uuid.v4(),
        name: 'Priya Mehta',
        phone: '+91 99876 11223',
        email: 'priya.mehta@example.com',
        policyName: 'Term Life Pro',
        premiumAmount: 120000,
        renewalDate: d(18),
        createdAt: now,
      ),
      Client(
        id: uuid.v4(),
        name: 'Neha Verma',
        phone: '+91 90000 22334',
        email: 'neha.verma@example.com',
        policyName: 'Family Floater',
        premiumAmount: 45000,
        renewalDate: d(6),
        createdAt: now,
      ),
      Client(
        id: uuid.v4(),
        name: 'Suresh Iyer',
        phone: '+91 90909 80808',
        email: 'suresh.iyer@example.com',
        policyName: 'Home Insurance',
        premiumAmount: 12000,
        renewalDate: d(45),
        createdAt: now,
      ),
      Client(
        id: uuid.v4(),
        name: 'Kavita Rao',
        phone: '+91 91111 22222',
        email: 'kavita.rao@example.com',
        policyName: 'ULIP Wealth',
        premiumAmount: 75000,
        renewalDate: d(0),
        createdAt: now,
      ),
    ];
    for (final c in samples) {
      await _repo.upsert(c);
    }
    _load();
  }

  Future<void> clearAll() async {
    for (final c in state) {
      await _repo.delete(c.id);
    }
    _load();
  }
}

final clientListProvider =
    StateNotifierProvider<ClientListNotifier, List<Client>>((ref) {
  return ClientListNotifier(ref.watch(clientRepositoryProvider));
});

final upcomingClientsProvider = Provider<List<Client>>((ref) {
  return ref.watch(clientListProvider).where((c) => c.isUpcoming).toList();
});

final overdueClientsProvider = Provider<List<Client>>((ref) {
  return ref.watch(clientListProvider).where((c) => c.isOverdue).toList();
});

final getSmartActionsProvider = Provider<GetSmartActions>((_) => GetSmartActions());

final smartActionsProvider = Provider<List<SmartAction>>((ref) {
  final usecase = ref.watch(getSmartActionsProvider);
  final clients = ref.watch(clientListProvider);
  return usecase(clients);
});

final generateReminderProvider =
    Provider<GenerateReminderMessage>((_) => GenerateReminderMessage());

final totalPremiumProvider = Provider<double>((ref) {
  return ref
      .watch(clientListProvider)
      .fold<double>(0, (sum, c) => sum + c.premiumAmount);
});

final premiumAtRiskProvider = Provider<double>((ref) {
  return ref
      .watch(clientListProvider)
      .where((c) => c.isOverdue || c.isUpcoming)
      .fold<double>(0, (sum, c) => sum + c.premiumAmount);
});

final weeklyRenewalsProvider = Provider<List<Client>>((ref) {
  final list = ref
      .watch(clientListProvider)
      .where((c) =>
          !c.isOverdue && c.daysUntilRenewal >= 0 && c.daysUntilRenewal <= 7)
      .toList()
    ..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
  return list;
});

final recentClientsProvider = Provider<List<Client>>((ref) {
  final list = [...ref.watch(clientListProvider)]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list.take(3).toList();
});
