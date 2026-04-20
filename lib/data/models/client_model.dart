import 'package:hive/hive.dart';

import '../../domain/entities/client.dart';

class ClientModel extends HiveObject {
  String id;
  String name;
  String phone;
  String email;
  String policyName;
  double premiumAmount;
  DateTime renewalDate;
  DateTime createdAt;
  String? categoryName;
  String? notes;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.policyName,
    required this.premiumAmount,
    required this.renewalDate,
    required this.createdAt,
    this.categoryName,
    this.notes,
  });

  factory ClientModel.fromEntity(Client c) => ClientModel(
        id: c.id,
        name: c.name,
        phone: c.phone,
        email: c.email,
        policyName: c.policyName,
        premiumAmount: c.premiumAmount,
        renewalDate: c.renewalDate,
        createdAt: c.createdAt,
        categoryName: c.category.name,
        notes: c.notes,
      );

  Client toEntity() => Client(
        id: id,
        name: name,
        phone: phone,
        email: email,
        policyName: policyName,
        premiumAmount: premiumAmount,
        renewalDate: renewalDate,
        createdAt: createdAt,
        category: ClientCategoryX.fromName(categoryName),
        notes: notes,
      );
}

class ClientModelAdapter extends TypeAdapter<ClientModel> {
  @override
  final int typeId = 1;

  @override
  ClientModel read(BinaryReader reader) {
    final fieldsCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < fieldsCount; i++) reader.readByte(): reader.read(),
    };
    return ClientModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      email: fields[3] as String,
      policyName: fields[4] as String,
      premiumAmount: fields[5] as double,
      renewalDate: fields[6] as DateTime,
      createdAt: fields[7] as DateTime,
      categoryName: fields[8] as String?,
      notes: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ClientModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.policyName)
      ..writeByte(5)
      ..write(obj.premiumAmount)
      ..writeByte(6)
      ..write(obj.renewalDate)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.categoryName)
      ..writeByte(9)
      ..write(obj.notes);
  }
}
