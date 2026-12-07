final class Reel {
  const Reel({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.viewCount,
  });

  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final int viewCount;
}
