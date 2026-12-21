import 'package:equatable/equatable.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:uuid/uuid.dart';

class NoteBlock extends Equatable {
  final String id;
  final NoteBlockType type;
  final String text;
  final List<RichTextSpan> spans;
  final NoteTextAlign align;
  final int indentLevel;
  final bool isChecked;
  final String? imageId;
  final int? imageWidth;
  final int? imageHeight;
  final bool isImageMinimized;

  NoteBlock({
    String? id,
    this.type = NoteBlockType.paragraph,
    this.text = '',
    List<RichTextSpan> spans = const <RichTextSpan>[],
    this.align = NoteTextAlign.left,
    this.indentLevel = 0,
    this.isChecked = false,
    this.imageId,
    this.imageWidth,
    this.imageHeight,
    this.isImageMinimized = false,
  }) : id = id ?? const Uuid().v4(),
       spans = spans.isEmpty
           ? const <RichTextSpan>[]
           : List<RichTextSpan>.unmodifiable(spans);

  const NoteBlock.withId({
    required this.id,
    this.type = NoteBlockType.paragraph,
    this.text = '',
    this.spans = const <RichTextSpan>[],
    this.align = NoteTextAlign.left,
    this.indentLevel = 0,
    this.isChecked = false,
    this.imageId,
    this.imageWidth,
    this.imageHeight,
    this.isImageMinimized = false,
  });

  bool get isTextBlock => type.isTextBlock;

  bool get isImageBlock =>
      type == NoteBlockType.image && imageId != null && imageId!.isNotEmpty;

  bool get isPlainDefaultParagraph =>
      type == NoteBlockType.paragraph &&
      align == NoteTextAlign.left &&
      indentLevel == 0 &&
      !isChecked &&
      spans.isEmpty &&
      imageId == null &&
      !isImageMinimized;

  NoteBlock copyWith({
    String? id,
    NoteBlockType? type,
    String? text,
    List<RichTextSpan>? spans,
    NoteTextAlign? align,
    int? indentLevel,
    bool? isChecked,
    String? imageId,
    int? imageWidth,
    int? imageHeight,
    bool? isImageMinimized,
  }) {
    final List<RichTextSpan> resolvedSpans = spans == null
        ? this.spans
        : (spans.isEmpty
              ? const <RichTextSpan>[]
              : List<RichTextSpan>.unmodifiable(spans));

    return NoteBlock.withId(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      spans: resolvedSpans,
      align: align ?? this.align,
      indentLevel: indentLevel ?? this.indentLevel,
      isChecked: isChecked ?? this.isChecked,
      imageId: imageId ?? this.imageId,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      isImageMinimized: isImageMinimized ?? this.isImageMinimized,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    type,
    text,
    spans,
    align,
    indentLevel,
    isChecked,
    imageId,
    imageWidth,
    imageHeight,
    isImageMinimized,
  ];
}
