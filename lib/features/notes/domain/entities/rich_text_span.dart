import 'package:equatable/equatable.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

class RichTextSpan extends Equatable {
  final int start;
  final int end;
  final RichInlineStyle style;

  const RichTextSpan({
    required this.start,
    required this.end,
    required this.style,
  });

  bool get isValid => start >= 0 && end > start && !style.isEmpty;

  RichTextSpan copyWith({int? start, int? end, RichInlineStyle? style}) {
    return RichTextSpan(
      start: start ?? this.start,
      end: end ?? this.end,
      style: style ?? this.style,
    );
  }

  @override
  List<Object?> get props => <Object?>[start, end, style];
}
