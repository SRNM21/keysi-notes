import 'package:equatable/equatable.dart';

class Note extends Equatable {
  final String id;
  final String? folderId;
  final String title;
  final String content;
  final bool isPinned;
  final bool isPrivate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    this.folderId,
    required this.title,
    required this.content,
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
    isPinned,
    isPrivate,
    createdAt,
    updatedAt,
  ];
}
