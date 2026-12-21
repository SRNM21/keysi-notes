import 'package:equatable/equatable.dart';

class EditorSelectionTarget extends Equatable {
  final String? blockId;
  final bool focusTitle;
  final int baseOffset;
  final int extentOffset;
  final bool clearFocus;

  const EditorSelectionTarget({
    this.blockId,
    this.focusTitle = false,
    this.baseOffset = 0,
    this.extentOffset = 0,
    this.clearFocus = false,
  });

  const EditorSelectionTarget.collapsed({
    required String blockId,
    required int offset,
  }) : this(blockId: blockId, baseOffset: offset, extentOffset: offset);

  const EditorSelectionTarget.range({
    required String blockId,
    required int start,
    required int end,
  }) : this(blockId: blockId, baseOffset: start, extentOffset: end);

  const EditorSelectionTarget.title({required int offset})
    : this(focusTitle: true, baseOffset: offset, extentOffset: offset);

  const EditorSelectionTarget.cleared() : this(clearFocus: true);

  @override
  List<Object?> get props => <Object?>[
    blockId,
    focusTitle,
    baseOffset,
    extentOffset,
    clearFocus,
  ];
}
