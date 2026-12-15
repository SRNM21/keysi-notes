import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:uuid/uuid.dart';

class ChecklistItem extends Equatable {
  final String id;
  final String text;
  final bool isCompleted;

  ChecklistItem({required this.text, this.isCompleted = false})
    : id = const Uuid().v4();

  const ChecklistItem._({
    required this.id,
    required this.text,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      AppStrings.checklistIdKey: id,
      AppStrings.checklistTextKey: text,
      AppStrings.checklistCompletedKey: isCompleted,
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem._(
      id: json[AppStrings.checklistIdKey] as String,
      text: json[AppStrings.checklistTextKey] as String,
      isCompleted: json[AppStrings.checklistCompletedKey] as bool? ?? false,
    );
  }

  ChecklistItem copyWith({String? id, String? text, bool? isCompleted}) {
    return ChecklistItem._(
      id: id ?? this.id,
      text: text ?? this.text,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, text, isCompleted];
}
