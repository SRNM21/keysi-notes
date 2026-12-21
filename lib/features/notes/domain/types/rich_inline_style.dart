import 'package:equatable/equatable.dart';

enum RichInlineAttribute { bold, italic, underline, strikethrough, highlight }

class RichInlineStyle extends Equatable {
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;
  final bool highlight;

  const RichInlineStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
    this.highlight = false,
  });

  static const RichInlineStyle empty = RichInlineStyle();

  bool get isEmpty =>
      !bold && !italic && !underline && !strikethrough && !highlight;

  bool has(RichInlineAttribute attribute) => switch (attribute) {
    RichInlineAttribute.bold => bold,
    RichInlineAttribute.italic => italic,
    RichInlineAttribute.underline => underline,
    RichInlineAttribute.strikethrough => strikethrough,
    RichInlineAttribute.highlight => highlight,
  };

  RichInlineStyle withAttribute(RichInlineAttribute attribute, bool enabled) {
    return switch (attribute) {
      RichInlineAttribute.bold => copyWith(bold: enabled),
      RichInlineAttribute.italic => copyWith(italic: enabled),
      RichInlineAttribute.underline => copyWith(underline: enabled),
      RichInlineAttribute.strikethrough => copyWith(strikethrough: enabled),
      RichInlineAttribute.highlight => copyWith(highlight: enabled),
    };
  }

  RichInlineStyle toggled(RichInlineAttribute attribute) =>
      withAttribute(attribute, !has(attribute));

  RichInlineStyle merge(RichInlineStyle other) {
    return RichInlineStyle(
      bold: bold || other.bold,
      italic: italic || other.italic,
      underline: underline || other.underline,
      strikethrough: strikethrough || other.strikethrough,
      highlight: highlight || other.highlight,
    );
  }

  RichInlineStyle intersect(RichInlineStyle other) {
    return RichInlineStyle(
      bold: bold && other.bold,
      italic: italic && other.italic,
      underline: underline && other.underline,
      strikethrough: strikethrough && other.strikethrough,
      highlight: highlight && other.highlight,
    );
  }

  RichInlineStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strikethrough,
    bool? highlight,
  }) {
    return RichInlineStyle(
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      strikethrough: strikethrough ?? this.strikethrough,
      highlight: highlight ?? this.highlight,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    bold,
    italic,
    underline,
    strikethrough,
    highlight,
  ];
}
