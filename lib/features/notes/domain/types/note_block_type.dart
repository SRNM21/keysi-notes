enum NoteBlockType {
  paragraph,
  heading1,
  heading2,
  heading3,
  bulletList,
  orderedList,
  checkbox,
  quote,
  divider,
  image;

  bool get isTextBlock =>
      this != NoteBlockType.divider && this != NoteBlockType.image;

  bool get isHeading =>
      this == NoteBlockType.heading1 ||
      this == NoteBlockType.heading2 ||
      this == NoteBlockType.heading3;
}
