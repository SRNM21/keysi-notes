import 'package:equatable/equatable.dart';

class Folder extends Equatable {
  final String id;
  final String name;
  final bool isPinned;
  final int noteCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Folder({
    required this.id,
    required this.name,
    required this.isPinned,
    required this.noteCount,
    required this.createdAt,
    required this.updatedAt,
  });

  Folder copyWith({
    String? id,
    String? name,
    bool? isPinned,
    int? noteCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Folder(
      id: id ?? this.id,
      name: name ?? this.name,
      isPinned: isPinned ?? this.isPinned,
      noteCount: noteCount ?? this.noteCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    isPinned,
    noteCount,
    createdAt,
    updatedAt,
  ];
}
