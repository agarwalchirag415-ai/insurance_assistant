import 'package:hive/hive.dart';

import '../../domain/entities/note_entry.dart';

class NoteModel extends HiveObject {
  String id;
  String clientId;
  String kindName;
  String text;
  DateTime createdAt;

  NoteModel({
    required this.id,
    required this.clientId,
    required this.kindName,
    required this.text,
    required this.createdAt,
  });

  factory NoteModel.fromEntity(NoteEntry n) => NoteModel(
        id: n.id,
        clientId: n.clientId,
        kindName: n.kind.name,
        text: n.text,
        createdAt: n.createdAt,
      );

  NoteEntry toEntity() => NoteEntry(
        id: id,
        clientId: clientId,
        kind: NoteKind.values.firstWhere(
          (k) => k.name == kindName,
          orElse: () => NoteKind.generic,
        ),
        text: text,
        createdAt: createdAt,
      );
}

class NoteModelAdapter extends TypeAdapter<NoteModel> {
  @override
  final int typeId = 2;

  @override
  NoteModel read(BinaryReader reader) {
    final fieldsCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < fieldsCount; i++) reader.readByte(): reader.read(),
    };
    return NoteModel(
      id: fields[0] as String,
      clientId: fields[1] as String,
      kindName: fields[2] as String,
      text: fields[3] as String,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, NoteModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.clientId)
      ..writeByte(2)
      ..write(obj.kindName)
      ..writeByte(3)
      ..write(obj.text)
      ..writeByte(4)
      ..write(obj.createdAt);
  }
}
