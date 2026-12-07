final class Reel {
  const Reel({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.viewCount,
    this.username,
    this.caption,
    this.audioTitle,
    this.avatarAsset,
    this.artworkAsset,
    this.metrics = const ReelMetrics(),
  });

  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final int viewCount;
  final String? username;
  final String? caption;
  final String? audioTitle;
  final String? avatarAsset;
  final String? artworkAsset;
  final ReelMetrics metrics;
}

final class ReelMetrics {
  const ReelMetrics({
    this.likes = 0,
    this.comments = 0,
    this.reposts = 0,
    this.shares = 0,
    this.saves = 0,
  });

  final int likes;
  final int comments;
  final int reposts;
  final int shares;
  final int saves;
}
