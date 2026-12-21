import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/config/app_strings.dart';
import 'package:keysi_notes/core/utils/note_document_codec.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_block.dart';
import 'package:keysi_notes/features/notes/domain/entities/note_document.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/note_block_type.dart';
import 'package:keysi_notes/features/notes/domain/types/note_text_align.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

void main() {
  group('NoteDocumentCodec', () {
    test(
      'round-trips full rich document with all block and inline features',
      () {
        final NoteDocument original = NoteDocument(
          blocks: <NoteBlock>[
            NoteBlock.withId(
              id: 'b1',
              type: NoteBlockType.heading1,
              text: 'Header 1',
            ),
            NoteBlock.withId(
              id: 'b2',
              text: 'Styled text',
              spans: const <RichTextSpan>[
                RichTextSpan(
                  start: 0,
                  end: 6,
                  style: RichInlineStyle(
                    bold: true,
                    italic: true,
                    underline: true,
                    strikethrough: true,
                    highlight: true,
                  ),
                ),
              ],
              align: NoteTextAlign.center,
              indentLevel: 2,
            ),
            const NoteBlock.withId(id: 'b3', type: NoteBlockType.divider),
            NoteBlock.withId(
              id: 'b4',
              type: NoteBlockType.checkbox,
              text: 'Buy strawberries',
              isChecked: true,
            ),
            NoteBlock.withId(
              id: 'b5',
              type: NoteBlockType.quote,
              text: 'Stay cozy',
              align: NoteTextAlign.right,
            ),
          ],
        );

        final String encoded = NoteDocumentCodec.encode(original);
        final NoteDocument decoded = NoteDocumentCodec.decode(encoded);

        expect(decoded, original);
        expect(NoteDocumentCodec.extractImageIds(encoded), isEmpty);
        expect(
          NoteDocumentCodec.extractPlainText(encoded),
          'Header 1\nStyled text\nBuy strawberries\nStay cozy',
        );
        expect(
          NoteDocumentCodec.extractPlainText(
            encoded,
          ).contains(AppStrings.docVersionKey),
          isFalse,
        );
      },
    );

    test('decodes plain text into a single paragraph block cleanly', () {
      final NoteDocument plain = NoteDocumentCodec.decode('Hello\nWorld');
      expect(plain.blocks, hasLength(1));
      expect(plain.blocks.first.type, NoteBlockType.paragraph);
      expect(plain.blocks.first.text, 'Hello\nWorld');
      expect(
        NoteDocumentCodec.extractPlainText('Hello\nWorld'),
        'Hello\nWorld',
      );
      expect(NoteDocumentCodec.extractImageIds('Hello\nWorld'), isEmpty);
    });

    test('encodes plain single paragraph compactly without JSON wrapper', () {
      final NoteDocument plain = NoteDocument(
        blocks: <NoteBlock>[NoteBlock(text: 'Just a simple note')],
      );

      expect(NoteDocumentCodec.encode(plain), 'Just a simple note');
    });

    test(
      'round-trips image blocks, extracts image IDs, and keeps plain text clean',
      () {
        final NoteDocument doc = NoteDocument(
          blocks: <NoteBlock>[
            const NoteBlock.withId(id: 't1', text: 'Photo caption above'),
            const NoteBlock.withId(
              id: 'img1',
              type: NoteBlockType.image,
              imageId: 'media-abc',
              imageWidth: 800,
              imageHeight: 600,
              isImageMinimized: true,
            ),
            const NoteBlock.withId(id: 't2', text: 'Caption below'),
          ],
        );

        final String encoded = NoteDocumentCodec.encode(doc);
        final NoteDocument decoded = NoteDocumentCodec.decode(encoded);

        expect(decoded, doc);
        expect(decoded.hasMeaningfulContent, isTrue);
        expect(decoded.imageCount, 1);
        expect(NoteDocumentCodec.extractImageIds(encoded), <String>{
          'media-abc',
        });
        expect(
          NoteDocumentCodec.extractPlainText(encoded),
          'Photo caption above\nCaption below',
        );
        expect(
          NoteDocumentCodec.extractPlainText(encoded).contains('media-abc'),
          isFalse,
        );
      },
    );
  });
}
