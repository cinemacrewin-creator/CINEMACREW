/// A movie review written by a member or an admin.
class Review {
  const Review({
    required this.id,
    required this.movieTitle,
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.createdAt,
    this.authorPhoto = '',
    this.authorIsAdmin = false,
    this.language,
    this.helpful = 0,
  });

  final String id;
  final String movieTitle;
  final String? language;
  final String authorId;
  final String authorName;
  final String authorPhoto; // asset/file path ('' = initials)
  final bool authorIsAdmin;
  final int rating; // 1–5
  final String text;
  final DateTime createdAt;
  final int helpful;

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }
}
