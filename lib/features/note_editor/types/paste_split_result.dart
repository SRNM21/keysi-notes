class PasteSplitResult {
  final List<String> lines;
  final int focusLine;
  final int focusOffset;

  const PasteSplitResult({
    required this.lines,
    required this.focusLine,
    required this.focusOffset,
  });
}
