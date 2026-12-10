class Helper {
  String cleanTitle(String title) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw Exception('Title cannot be empty');
    }
    return trimmedTitle;
  }

}