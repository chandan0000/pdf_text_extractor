class PageText {
  final int pageNumber;
  final String text;

  PageText({required this.pageNumber, required this.text});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PageText &&
          runtimeType == other.runtimeType &&
          pageNumber == other.pageNumber &&
          text == other.text;

  @override
  int get hashCode => pageNumber.hashCode ^ text.hashCode;
}
