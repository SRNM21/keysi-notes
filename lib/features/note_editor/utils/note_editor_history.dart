import 'dart:collection';

import 'package:equatable/equatable.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/note_editor/types/editor_selection_target.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';

class NoteEditorSnapshot extends Equatable {
  final String title;
  final NoteDocument document;
  final EditorSelectionTarget? selectionTarget;

  const NoteEditorSnapshot({
    required this.title,
    required this.document,
    this.selectionTarget,
  });

  @override
  List<Object?> get props => <Object?>[title, document, selectionTarget];
}

class NoteEditorHistory {
  final int maxEntries;
  final Duration coalesceDuration;

  final ListQueue<NoteEditorSnapshot> _undoStack =
      ListQueue<NoteEditorSnapshot>();
  final ListQueue<NoteEditorSnapshot> _redoStack =
      ListQueue<NoteEditorSnapshot>();

  DateTime? _lastTypingTime;
  String? _lastFieldKey;
  bool? _lastWasInsertion;

  NoteEditorHistory({
    this.maxEntries = AppDimensions.maxUndoHistoryEntries,
    this.coalesceDuration = AppDimensions.undoCoalesceDuration,
  });

  bool get canUndo => _undoStack.isNotEmpty;

  bool get canRedo => _redoStack.isNotEmpty;

  void recordDiscrete(NoteEditorSnapshot beforeSnapshot) {
    _pushUndo(beforeSnapshot);
    _redoStack.clear();
    _resetBurst();
  }

  void recordTyping({
    required NoteEditorSnapshot beforeSnapshot,
    required String fieldKey,
    required bool isInsertion,
    required bool forceBoundary,
    DateTime? timestamp,
  }) {
    final DateTime now = timestamp ?? DateTime.now();
    final bool sameBurst =
        !forceBoundary &&
        _lastTypingTime != null &&
        _lastFieldKey == fieldKey &&
        _lastWasInsertion == isInsertion &&
        now.difference(_lastTypingTime!) <= coalesceDuration;

    if (!sameBurst) {
      _pushUndo(beforeSnapshot);
    }

    _redoStack.clear();
    _lastTypingTime = now;
    _lastFieldKey = fieldKey;
    _lastWasInsertion = isInsertion;
  }

  NoteEditorSnapshot? undo(NoteEditorSnapshot currentSnapshot) {
    if (_undoStack.isEmpty) {
      return null;
    }

    final NoteEditorSnapshot previous = _undoStack.removeLast();
    _redoStack.addLast(currentSnapshot);
    _resetBurst();
    return previous;
  }

  NoteEditorSnapshot? redo(NoteEditorSnapshot currentSnapshot) {
    if (_redoStack.isEmpty) {
      return null;
    }

    final NoteEditorSnapshot next = _redoStack.removeLast();
    _undoStack.addLast(currentSnapshot);
    _resetBurst();
    return next;
  }

  void clear() {
    _undoStack.clear();
    _redoStack.clear();
    _resetBurst();
  }

  void _pushUndo(NoteEditorSnapshot snapshot) {
    _undoStack.addLast(snapshot);
    if (_undoStack.length > maxEntries) {
      _undoStack.removeFirst();
    }
  }

  void _resetBurst() {
    _lastTypingTime = null;
    _lastFieldKey = null;
    _lastWasInsertion = null;
  }
}
