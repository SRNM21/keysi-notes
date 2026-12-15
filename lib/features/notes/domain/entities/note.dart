import 'package:equatable/equatable.dart';
import 'package:keysi_notes/features/notes/domain/types/note_type.dart';

export 'package:keysi_notes/features/notes/domain/types/note_type.dart';

class Note extends Equatable {
  final String id;
  final String? folderId;
  final String title;
  final String content;
  final NoteType type;
  final bool isPinned;
  final bool isPrivate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    this.folderId,
    required this.title,
    required this.content,
    required this.type,
    required this.isPinned,
    required this.isPrivate,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => <Object?>[
    id,
    folderId,
    title,
    content,
    type,
    isPinned,
    isPrivate,
    createdAt,
    updatedAt,
  ];
}
