enum ClientCategory { health, motor, life, term, ulip, home, travel, other }

extension ClientCategoryX on ClientCategory {
  String get label {
    switch (this) {
      case ClientCategory.health:
        return 'Health';
      case ClientCategory.motor:
        return 'Motor';
      case ClientCategory.life:
        return 'Life';
      case ClientCategory.term:
        return 'Term';
      case ClientCategory.ulip:
        return 'ULIP';
      case ClientCategory.home:
        return 'Home';
      case ClientCategory.travel:
        return 'Travel';
      case ClientCategory.other:
        return 'Other';
    }
  }

  static ClientCategory fromName(String? name) {
    if (name == null) return ClientCategory.other;
    return ClientCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ClientCategory.other,
    );
  }
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String policyName;
  final double premiumAmount;
  final DateTime renewalDate;
  final DateTime createdAt;
  final ClientCategory category;
  final String? notes;

  const Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.policyName,
    required this.premiumAmount,
    required this.renewalDate,
    required this.createdAt,
    this.category = ClientCategory.other,
    this.notes,
  });

  Client copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? policyName,
    double? premiumAmount,
    DateTime? renewalDate,
    DateTime? createdAt,
    ClientCategory? category,
    String? notes,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      policyName: policyName ?? this.policyName,
      premiumAmount: premiumAmount ?? this.premiumAmount,
      renewalDate: renewalDate ?? this.renewalDate,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      notes: notes ?? this.notes,
    );
  }

  int get daysUntilRenewal {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final renewal =
        DateTime(renewalDate.year, renewalDate.month, renewalDate.day);
    return renewal.difference(today).inDays;
  }

  bool get isOverdue => daysUntilRenewal < 0;
  bool get isUpcoming => daysUntilRenewal >= 0 && daysUntilRenewal <= 7;
  bool get isHighValue => premiumAmount >= 50000;
}
