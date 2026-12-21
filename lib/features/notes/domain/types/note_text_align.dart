import 'dart:ui';

enum NoteTextAlign {
  left,
  center,
  right;

  TextAlign get textAlign => switch (this) {
    NoteTextAlign.left => TextAlign.left,
    NoteTextAlign.center => TextAlign.center,
    NoteTextAlign.right => TextAlign.right,
  };
}
