enum NoteKind { call, meeting, message, payment, generic }

extension NoteKindX on NoteKind {
  String get label {
    switch (this) {
      case NoteKind.call:
        return 'Call';
      case NoteKind.meeting:
        return 'Meeting';
      case NoteKind.message:
        return 'Message';
      case NoteKind.payment:
        return 'Payment';
      case NoteKind.generic:
        return 'Note';
    }
  }
}

class NoteEntry {
  final String id;
  final String clientId;
  final NoteKind kind;
  final String text;
  final DateTime createdAt;

  const NoteEntry({
    required this.id,
    required this.clientId,
    required this.kind,
    required this.text,
    required this.createdAt,
  });
}
