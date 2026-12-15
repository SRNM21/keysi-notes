extension IntCount on int {
  String pluralize(String singular, {String? plural}) =>
      '$this ${this == 1 ? singular : (plural ?? '${singular}s')}';
}
