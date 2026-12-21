import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/features/note_editor/utils/note_editor_history.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';

void main() {
  NoteEditorSnapshot makeSnapshot(String title, String body) {
    return NoteEditorSnapshot(
      title: title,
      document: NoteDocument(
        blocks: <NoteBlock>[NoteBlock.withId(id: 'b1', text: body)],
      ),
    );
  }

  group('NoteEditorHistory', () {
    test(
      'coalesces continuous typing bursts and splits on pause or discrete edits',
      () {
        final NoteEditorHistory history = NoteEditorHistory(
          coalesceDuration: const Duration(milliseconds: 500),
        );
        final DateTime t0 = DateTime(2026, 12, 16, 12);

        history.recordTyping(
          beforeSnapshot: makeSnapshot('', ''),
          fieldKey: 'b1',
          isInsertion: true,
          forceBoundary: false,
          timestamp: t0,
        );
        history.recordTyping(
          beforeSnapshot: makeSnapshot('', 'H'),
          fieldKey: 'b1',
          isInsertion: true,
          forceBoundary: false,
          timestamp: t0.add(const Duration(milliseconds: 100)),
        );
        history.recordTyping(
          beforeSnapshot: makeSnapshot('', 'Hi'),
          fieldKey: 'b1',
          isInsertion: true,
          forceBoundary: false,
          timestamp: t0.add(const Duration(milliseconds: 900)),
        );

        final NoteEditorSnapshot? undo1 = history.undo(makeSnapshot('', 'Hi!'));
        expect(undo1?.document.plainText, 'Hi');
        expect(history.canRedo, isTrue);

        final NoteEditorSnapshot? undo2 = history.undo(undo1!);
        expect(undo2?.document.plainText, '');
        expect(history.canUndo, isFalse);

        final NoteEditorSnapshot? redo1 = history.redo(undo2!);
        expect(redo1?.document.plainText, 'Hi');

        history.recordDiscrete(redo1!);
        expect(history.canRedo, isFalse);
      },
    );

    test('caps undo stack to maxEntries', () {
      final NoteEditorHistory history = NoteEditorHistory(maxEntries: 2);
      history.recordDiscrete(makeSnapshot('', '0'));
      history.recordDiscrete(makeSnapshot('', '1'));
      history.recordDiscrete(makeSnapshot('', '2'));

      expect(history.undo(makeSnapshot('', '3'))?.document.plainText, '2');
      expect(history.undo(makeSnapshot('', '2'))?.document.plainText, '1');
      expect(history.undo(makeSnapshot('', '1')), isNull);
    });
  });
}
