class ReelFollowDemoState {
  final Set<String> _authors = {};

  bool isFollowing(String authorId) => _authors.contains(authorId);

  void toggle(String authorId) {
    if (!_authors.add(authorId)) _authors.remove(authorId);
  }
}
