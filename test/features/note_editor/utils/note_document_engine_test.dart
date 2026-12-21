import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_dimensions.dart';
import 'package:keysi_notes/features/note_editor/utils/note_document_engine.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

void main() {
  group('NoteDocumentEngine', () {
    test(
      'isolates target line when toggling heading, alignment, or indent inside a multiline paragraph',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 'p1', text: 'Line 1\nLine 2\nLine 3'),
          ],
        );

        final NoteDocumentMutation headingResult =
            NoteDocumentEngine.toggleBlockType(
              document: doc,
              blockId: 'p1',
              selectionStart: 8,
              selectionEnd: 10,
              targetType: NoteBlockType.heading1,
            );

        expect(headingResult.document.blocks, hasLength(3));
        expect(headingResult.document.blocks[0].text, 'Line 1');
        expect(headingResult.document.blocks[0].type, NoteBlockType.paragraph);
        expect(headingResult.document.blocks[1].text, 'Line 2');
        expect(headingResult.document.blocks[1].type, NoteBlockType.heading1);
        expect(headingResult.document.blocks[2].text, 'Line 3');
        expect(headingResult.document.blocks[2].type, NoteBlockType.paragraph);
        expect(headingResult.selectionTarget?.baseOffset, 1);
        expect(headingResult.selectionTarget?.extentOffset, 3);

        final NoteDocumentMutation alignResult =
            NoteDocumentEngine.setAlignment(
              document: headingResult.document,
              blockId: headingResult.document.blocks[1].id,
              selectionStart: 0,
              selectionEnd: 0,
              align: NoteTextAlign.center,
            );
        expect(alignResult.document.blocks[1].align, NoteTextAlign.center);

        final NoteDocumentMutation indentResult =
            NoteDocumentEngine.adjustIndent(
              document: alignResult.document,
              blockId: alignResult.document.blocks[1].id,
              selectionStart: 0,
              selectionEnd: 0,
              delta: 1,
            );
        expect(indentResult.document.blocks[1].indentLevel, 1);
      },
    );

    test('clamps indentation between 0 and editorMaxIndentLevel', () {
      NoteDocument doc = NoteDocument(
        blocks: <NoteBlock>[const NoteBlock.withId(id: 'b1', text: 'Indented')],
      );

      for (int i = 0; i < AppDimensions.editorMaxIndentLevel + 3; i++) {
        final NoteDocumentMutation next = NoteDocumentEngine.adjustIndent(
          document: doc,
          blockId: 'b1',
          selectionStart: 0,
          selectionEnd: 0,
          delta: 1,
        );
        doc = next.document;
      }

      expect(doc.blocks.first.indentLevel, AppDimensions.editorMaxIndentLevel);

      final NoteDocumentMutation outdented = NoteDocumentEngine.adjustIndent(
        document: doc,
        blockId: 'b1',
        selectionStart: 0,
        selectionEnd: 0,
        delta: -1,
      );
      expect(
        outdented.document.blocks.first.indentLevel,
        AppDimensions.editorMaxIndentLevel - 1,
      );
    });

    test('continues checkboxes on Enter and exits empty checkbox on Enter', () {
      final NoteDocument doc = NoteDocument(
        blocks: <NoteBlock>[
          const NoteBlock.withId(
            id: 'c1',
            type: NoteBlockType.checkbox,
            text: 'Task 1',
          ),
        ],
      );

      final NoteDocumentMutation split = NoteDocumentEngine.updateBlockText(
        document: doc,
        blockId: 'c1',
        newText: 'Task 1\n',
        newSpans: const <RichTextSpan>[],
        cursorOffset: 7,
      );

      expect(split.document.blocks, hasLength(2));
      expect(split.document.blocks[0].text, 'Task 1');
      expect(split.document.blocks[1].type, NoteBlockType.checkbox);
      expect(split.document.blocks[1].text, isEmpty);
      expect(split.selectionTarget?.blockId, split.document.blocks[1].id);
      expect(split.selectionTarget?.baseOffset, 0);

      final NoteDocumentMutation exited = NoteDocumentEngine.updateBlockText(
        document: split.document,
        blockId: split.document.blocks[1].id,
        newText: '\n',
        newSpans: const <RichTextSpan>[],
        cursorOffset: 1,
      );

      expect(exited.document.blocks, hasLength(2));
      expect(exited.document.blocks[1].type, NoteBlockType.paragraph);
      expect(exited.document.blocks[1].text, isEmpty);
    });

    test(
      'inserts divider and removes it cleanly with backspace from following block',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 'p1', text: 'AboveBelow'),
          ],
        );

        final NoteDocumentMutation inserted = NoteDocumentEngine.insertDivider(
          document: doc,
          blockId: 'p1',
          selectionStart: 5,
          selectionEnd: 5,
        );

        expect(inserted.document.blocks, hasLength(3));
        expect(inserted.document.blocks[0].text, 'Above');
        expect(inserted.document.blocks[1].type, NoteBlockType.divider);
        expect(inserted.document.blocks[2].text, 'Below');

        final NoteDocumentMutation removed =
            NoteDocumentEngine.handleBackspaceAtStart(
              document: inserted.document,
              blockId: inserted.document.blocks[2].id,
            );

        expect(removed.document.blocks, hasLength(2));
        expect(removed.document.blocks[0].text, 'Above');
        expect(removed.document.blocks[1].text, 'Below');
      },
    );

    test(
      'backspace at start unformats step by step then merges preserving spans',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(
              id: 'b1',
              text: 'Hello ',
              spans: <RichTextSpan>[
                RichTextSpan(
                  start: 0,
                  end: 5,
                  style: RichInlineStyle(bold: true),
                ),
              ],
            ),
            const NoteBlock.withId(
              id: 'b2',
              type: NoteBlockType.quote,
              text: 'World',
              spans: <RichTextSpan>[
                RichTextSpan(
                  start: 0,
                  end: 5,
                  style: RichInlineStyle(italic: true),
                ),
              ],
              indentLevel: 1,
            ),
          ],
        );

        final NoteDocumentMutation step1 =
            NoteDocumentEngine.handleBackspaceAtStart(
              document: doc,
              blockId: 'b2',
            );
        expect(step1.document.blocks[1].indentLevel, 0);
        expect(step1.document.blocks[1].type, NoteBlockType.quote);

        final NoteDocumentMutation step2 =
            NoteDocumentEngine.handleBackspaceAtStart(
              document: step1.document,
              blockId: 'b2',
            );
        expect(step2.document.blocks[1].type, NoteBlockType.paragraph);

        final NoteDocumentMutation step3 =
            NoteDocumentEngine.handleBackspaceAtStart(
              document: step2.document,
              blockId: 'b2',
            );
        expect(step3.document.blocks, hasLength(1));
        expect(step3.document.blocks.first.text, 'Hello World');
        expect(step3.document.blocks.first.spans, <RichTextSpan>[
          const RichTextSpan(
            start: 0,
            end: 5,
            style: RichInlineStyle(bold: true),
          ),
          const RichTextSpan(
            start: 6,
            end: 11,
            style: RichInlineStyle(italic: true),
          ),
        ]);
        expect(step3.selectionTarget?.baseOffset, 6);
      },
    );

    test('computes ordered list numbering including nested sub-lists', () {
      final NoteDocument doc = NoteDocument(
        blocks: <NoteBlock>[
          const NoteBlock.withId(
            id: 'o1',
            type: NoteBlockType.orderedList,
            text: 'One',
          ),
          const NoteBlock.withId(
            id: 'o2',
            type: NoteBlockType.orderedList,
            text: 'Two',
          ),
          const NoteBlock.withId(
            id: 'o3',
            type: NoteBlockType.orderedList,
            text: 'Sub One',
            indentLevel: 1,
          ),
          const NoteBlock.withId(
            id: 'o4',
            type: NoteBlockType.orderedList,
            text: 'Sub Two',
            indentLevel: 1,
          ),
          const NoteBlock.withId(
            id: 'o5',
            type: NoteBlockType.orderedList,
            text: 'Three',
          ),
          const NoteBlock.withId(id: 'p1', text: 'Break'),
          const NoteBlock.withId(
            id: 'o6',
            type: NoteBlockType.orderedList,
            text: 'Restart One',
          ),
        ],
      );

      expect(doc.orderedListNumberFor(0), 1);
      expect(doc.orderedListNumberFor(1), 2);
      expect(doc.orderedListNumberFor(2), 1);
      expect(doc.orderedListNumberFor(3), 2);
      expect(doc.orderedListNumberFor(4), 3);
      expect(doc.orderedListNumberFor(6), 1);
    });

    test(
      'inserts image block at cursor, deletes image, and handles backspace cleanly after image',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 'p1', text: 'HelloWorld'),
          ],
        );

        final NoteDocumentMutation inserted = NoteDocumentEngine.insertImage(
          document: doc,
          blockId: 'p1',
          selectionStart: 5,
          selectionEnd: 5,
          imageId: 'img-1',
          imageWidth: 1200,
          imageHeight: 900,
        );

        expect(inserted.document.blocks, hasLength(3));
        expect(inserted.document.blocks[0].text, 'Hello');
        expect(inserted.document.blocks[1].type, NoteBlockType.image);
        expect(inserted.document.blocks[1].imageId, 'img-1');
        expect(inserted.document.blocks[1].imageWidth, 1200);
        expect(inserted.document.blocks[1].imageHeight, 900);
        expect(inserted.document.blocks[2].text, 'World');

        final NoteDocumentMutation backspaced =
            NoteDocumentEngine.handleBackspaceAtStart(
              document: inserted.document,
              blockId: inserted.document.blocks[2].id,
            );

        expect(backspaced.document.blocks, hasLength(2));
        expect(backspaced.document.blocks[0].text, 'Hello');
        expect(backspaced.document.blocks[1].text, 'World');

        final NoteDocumentMutation deletedDirectly =
            NoteDocumentEngine.deleteImage(
              document: inserted.document,
              blockId: inserted.document.blocks[1].id,
            );
        expect(deletedDirectly.document.blocks, hasLength(2));
        expect(deletedDirectly.document.blocks[0].text, 'Hello');
        expect(deletedDirectly.document.blocks[1].text, 'World');
      },
    );

    test(
      'inserts image without leaving empty trailing or boundary newlines',
      () {
        final NoteDocument emptyDoc = NoteDocument.empty();
        final NoteDocumentMutation onEmpty = NoteDocumentEngine.insertImage(
          document: emptyDoc,
          blockId: emptyDoc.blocks.first.id,
          imageId: 'img-only',
        );
        expect(onEmpty.document.blocks, hasLength(1));
        expect(onEmpty.document.blocks.first.type, NoteBlockType.image);
        expect(onEmpty.selectionTarget?.clearFocus, isTrue);

        final NoteDocument withTrailingNewline = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 'p1', text: 'Hello\n'),
          ],
        );
        final NoteDocumentMutation afterNewline =
            NoteDocumentEngine.insertImage(
              document: withTrailingNewline,
              blockId: 'p1',
              selectionStart: 6,
              selectionEnd: 6,
              imageId: 'img-after',
            );
        expect(afterNewline.document.blocks, hasLength(2));
        expect(afterNewline.document.blocks[0].text, 'Hello');
        expect(afterNewline.document.blocks[1].type, NoteBlockType.image);
        expect(afterNewline.selectionTarget?.clearFocus, isTrue);

        final NoteDocument multilineDoc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 'p1', text: 'Line 1\n\nLine 2'),
          ],
        );
        final NoteDocumentMutation inMiddle = NoteDocumentEngine.insertImage(
          document: multilineDoc,
          blockId: 'p1',
          selectionStart: 7,
          selectionEnd: 7,
          imageId: 'img-mid',
        );
        expect(inMiddle.document.blocks, hasLength(3));
        expect(inMiddle.document.blocks[0].text, 'Line 1');
        expect(inMiddle.document.blocks[1].type, NoteBlockType.image);
        expect(inMiddle.document.blocks[2].text, 'Line 2');

        final NoteDocument withTempEmpty = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(
              id: 'i1',
              type: NoteBlockType.image,
              imageId: 'img-1',
            ),
            const NoteBlock.withId(id: 'p2'),
          ],
        );
        final NoteDocumentMutation secondImage = NoteDocumentEngine.insertImage(
          document: withTempEmpty,
          blockId: 'p2',
          imageId: 'img-2',
        );
        expect(secondImage.document.blocks, hasLength(2));
        expect(secondImage.document.blocks[0].imageId, 'img-1');
        expect(secondImage.document.blocks[1].imageId, 'img-2');
      },
    );

    test(
      'toggles image minimized state back and forth and ignores non-image blocks',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 't1', text: 'Caption'),
            const NoteBlock.withId(
              id: 'img1',
              type: NoteBlockType.image,
              imageId: 'media-1',
              imageWidth: 800,
              imageHeight: 600,
            ),
          ],
        );

        final NoteDocumentMutation ignored = NoteDocumentEngine.toggleImageSize(
          document: doc,
          blockId: 't1',
        );
        expect(ignored.didChange, isFalse);

        final NoteDocumentMutation minimized =
            NoteDocumentEngine.toggleImageSize(document: doc, blockId: 'img1');
        expect(minimized.didChange, isTrue);
        expect(minimized.requiresControllerSync, isFalse);
        expect(minimized.document.blocks[1].isImageMinimized, isTrue);

        final NoteDocumentMutation restored =
            NoteDocumentEngine.toggleImageSize(
              document: minimized.document,
              blockId: 'img1',
            );
        expect(restored.didChange, isTrue);
        expect(restored.document.blocks[1].isImageMinimized, isFalse);
      },
    );
  });
}
