/// A short video posted by a professional.
///
/// [source] is either an https URL (sample reels, streamed) or an absolute
/// file path on the device (reels uploaded from the phone in this session).
class Reel {
  const Reel({
    required this.id,
    required this.professionalId,
    required this.source,
    required this.poster,
    required this.caption,
    required this.postedAt,
    this.likes = 0,
    this.views = 0,
  });

  final String id;
  final String professionalId;
  final String source;
  final String poster; // asset or file path shown while the video loads
  final String caption;
  final DateTime postedAt;
  final int likes;
  final int views;

  bool get isNetwork => source.startsWith('http');
}
