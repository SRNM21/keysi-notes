import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysi_notes/core/theme/app_colors.dart';
import 'package:keysi_notes/core/utils/rich_text_span_utils.dart';
import 'package:keysi_notes/features/notes/domain/entities/rich_text_span.dart';
import 'package:keysi_notes/features/notes/domain/types/rich_inline_style.dart';

void main() {
  group('RichTextSpanUtils', () {
    test(
      'normalize merges adjacent identical styles and resolves overlaps',
      () {
        final List<RichTextSpan>
        normalized = RichTextSpanUtils.normalize(const <RichTextSpan>[
          RichTextSpan(start: 4, end: 8, style: RichInlineStyle(italic: true)),
          RichTextSpan(start: 0, end: 6, style: RichInlineStyle(bold: true)),
          RichTextSpan(start: 8, end: 10, style: RichInlineStyle(italic: true)),
        ], 10);

        expect(normalized, <RichTextSpan>[
          const RichTextSpan(
            start: 0,
            end: 4,
            style: RichInlineStyle(bold: true),
          ),
          const RichTextSpan(
            start: 4,
            end: 6,
            style: RichInlineStyle(bold: true, italic: true),
          ),
          const RichTextSpan(
            start: 6,
            end: 10,
            style: RichInlineStyle(italic: true),
          ),
        ]);
      },
    );

    test(
      'toggleAttributeInRange toggles on, stacks, and toggles off cleanly',
      () {
        final List<RichTextSpan> bolded =
            RichTextSpanUtils.toggleAttributeInRange(
              spans: const <RichTextSpan>[],
              textLength: 11,
              start: 6,
              end: 11,
              attribute: RichInlineAttribute.bold,
            );

        expect(bolded, <RichTextSpan>[
          const RichTextSpan(
            start: 6,
            end: 11,
            style: RichInlineStyle(bold: true),
          ),
        ]);

        final List<RichTextSpan> stacked =
            RichTextSpanUtils.toggleAttributeInRange(
              spans: bolded,
              textLength: 11,
              start: 6,
              end: 11,
              attribute: RichInlineAttribute.highlight,
            );

        expect(stacked, <RichTextSpan>[
          const RichTextSpan(
            start: 6,
            end: 11,
            style: RichInlineStyle(bold: true, highlight: true),
          ),
        ]);

        final List<RichTextSpan> unbolded =
            RichTextSpanUtils.toggleAttributeInRange(
              spans: stacked,
              textLength: 11,
              start: 6,
              end: 11,
              attribute: RichInlineAttribute.bold,
            );

        expect(unbolded, <RichTextSpan>[
          const RichTextSpan(
            start: 6,
            end: 11,
            style: RichInlineStyle(highlight: true),
          ),
        ]);
      },
    );

    test(
      'reconcileEdit preserves spans and applies typing style accurately',
      () {
        const List<RichTextSpan> initial = <RichTextSpan>[
          RichTextSpan(start: 0, end: 5, style: RichInlineStyle(bold: true)),
        ];

        final List<RichTextSpan> afterInsert = RichTextSpanUtils.reconcileEdit(
          oldText: 'Hello world',
          newText: 'Hello big world',
          oldSpans: initial,
          typingStyle: const RichInlineStyle(italic: true),
          newSelection: const TextSelection.collapsed(offset: 10),
        );

        expect(afterInsert, <RichTextSpan>[
          const RichTextSpan(
            start: 0,
            end: 5,
            style: RichInlineStyle(bold: true),
          ),
          const RichTextSpan(
            start: 6,
            end: 10,
            style: RichInlineStyle(italic: true),
          ),
        ]);

        final List<RichTextSpan> afterDuplicateInsert =
            RichTextSpanUtils.reconcileEdit(
              oldText: 'aaa',
              newText: 'aaaa',
              oldSpans: const <RichTextSpan>[
                RichTextSpan(
                  start: 1,
                  end: 2,
                  style: RichInlineStyle(underline: true),
                ),
              ],
              typingStyle: const RichInlineStyle(strikethrough: true),
              newSelection: const TextSelection.collapsed(offset: 3),
            );

        expect(afterDuplicateInsert, <RichTextSpan>[
          const RichTextSpan(
            start: 1,
            end: 2,
            style: RichInlineStyle(underline: true),
          ),
          const RichTextSpan(
            start: 2,
            end: 3,
            style: RichInlineStyle(strikethrough: true),
          ),
        ]);
      },
    );

    test('clampOffsetToValidUtf16 never splits a surrogate pair', () {
      const String emojiText = 'A🍓B';
      expect(RichTextSpanUtils.clampOffsetToValidUtf16(emojiText, 2), 1);
      expect(RichTextSpanUtils.clampOffsetToValidUtf16(emojiText, 3), 3);
    });

    test('buildTextSpan applies inline styles across gapped ranges', () {
      const TextStyle baseStyle = TextStyle(fontSize: 16);
      final TextSpan result = RichTextSpanUtils.buildTextSpan(
        text: 'Hello pink world',
        spans: const <RichTextSpan>[
          RichTextSpan(
            start: 0,
            end: 5,
            style: RichInlineStyle(bold: true, underline: true),
          ),
          RichTextSpan(
            start: 6,
            end: 10,
            style: RichInlineStyle(
              italic: true,
              strikethrough: true,
              highlight: true,
            ),
          ),
        ],
        baseStyle: baseStyle,
        highlightColor: AppColors.editorHighlightLight,
      );

      final List<InlineSpan> children = result.children!;
      expect(children, hasLength(4));

      final TextSpan first = children[0] as TextSpan;
      expect(first.text, 'Hello');
      expect(first.style?.fontWeight, FontWeight.w700);
      expect(first.style?.decoration, TextDecoration.underline);

      final TextSpan gap = children[1] as TextSpan;
      expect(gap.text, ' ');
      expect(gap.style, isNull);

      final TextSpan second = children[2] as TextSpan;
      expect(second.text, 'pink');
      expect(second.style?.fontStyle, FontStyle.italic);
      expect(second.style?.decoration, TextDecoration.lineThrough);
      expect(second.style?.backgroundColor, AppColors.editorHighlightLight);

      final TextSpan tail = children[3] as TextSpan;
      expect(tail.text, ' world');
      expect(tail.style, isNull);
    });

    test('buildTextSpan returns single span for unstyled or empty text', () {
      const TextStyle baseStyle = TextStyle(fontSize: 14);
      final TextSpan empty = RichTextSpanUtils.buildTextSpan(
        text: '',
        spans: const <RichTextSpan>[],
        baseStyle: baseStyle,
        highlightColor: AppColors.editorHighlightLight,
      );
      expect(empty.text, '');
      expect(empty.children, isNull);

      final TextSpan plain = RichTextSpanUtils.buildTextSpan(
        text: 'Plain text',
        spans: const <RichTextSpan>[],
        baseStyle: baseStyle,
        highlightColor: AppColors.editorHighlightLight,
      );
      expect(plain.text, 'Plain text');
      expect(plain.children, isNull);
    });
  });
}
