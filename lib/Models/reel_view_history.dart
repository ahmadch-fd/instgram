final class ReelViewPoint {
  const ReelViewPoint(this.date, this.views);

  factory ReelViewPoint.fromJson(Map<String, dynamic> json) => ReelViewPoint(
    DateTime.parse(json['date'] as String).toUtc(),
    json['views'] as int,
  );

  final DateTime date;
  final int views;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date.toUtc().toIso8601String(),
    'views': views,
  };
}

final class ReelViewSeries {
  ReelViewSeries(
    Iterable<ReelViewPoint> input, {
    this.isComplete = false,
    bool dailyIncrements = false,
  }) : points = _normalize(input, dailyIncrements);

  final bool isComplete;
  final List<ReelViewPoint> points;

  static List<ReelViewPoint> _normalize(
    Iterable<ReelViewPoint> input,
    bool dailyIncrements,
  ) {
    final viewsByDate = <DateTime, int>{};
    for (final point in input) {
      final date = DateTime.utc(
        point.date.year,
        point.date.month,
        point.date.day,
      );
      viewsByDate[date] = dailyIncrements
          ? (viewsByDate[date] ?? 0) + point.views
          : point.views;
    }
    final dates = viewsByDate.keys.toList()..sort();
    var total = 0;
    return List.unmodifiable([
      for (final date in dates)
        ReelViewPoint(
          date,
          dailyIncrements ? (total += viewsByDate[date]!) : viewsByDate[date]!,
        ),
    ]);
  }
}

final class ReelViewHistory {
  factory ReelViewHistory({
    ReelViewSeries? all,
    ReelViewSeries? followers,
    ReelViewSeries? nonFollowers,
  }) {
    final total = all?.points ?? _deriveTotal(followers, nonFollowers);
    final followerPoints = followers?.points ?? const <ReelViewPoint>[];
    final nonFollowerPoints = nonFollowers?.points ?? const <ReelViewPoint>[];
    final dates = {
      for (final series in [total, followerPoints, nonFollowerPoints])
        for (final point in series) point.date,
    }.toList()..sort();
    return ReelViewHistory._(
      all: total,
      followers: followerPoints,
      nonFollowers: nonFollowerPoints,
      start: dates.firstOrNull,
      end: dates.lastOrNull,
    );
  }

  const ReelViewHistory._({
    required this.all,
    required this.followers,
    required this.nonFollowers,
    required this.start,
    required this.end,
  });

  factory ReelViewHistory.fromJson(Map<String, dynamic> json) =>
      ReelViewHistory(
        all: _seriesFromJson(json['all']),
        followers: _seriesFromJson(json['followers']),
        nonFollowers: _seriesFromJson(json['nonFollowers']),
      );

  static ReelViewSeries? _seriesFromJson(Object? raw) {
    if (raw is! List) return null;
    final points = <ReelViewPoint>[
      for (final item in raw)
        if (item is Map<String, dynamic>) ReelViewPoint.fromJson(item),
    ];
    return ReelViewSeries(points, isComplete: true);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'all': [for (final p in all) p.toJson()],
    'followers': [for (final p in followers) p.toJson()],
    'nonFollowers': [for (final p in nonFollowers) p.toJson()],
  };

  final List<ReelViewPoint> all;
  final List<ReelViewPoint> followers;
  final List<ReelViewPoint> nonFollowers;
  final DateTime? start;
  final DateTime? end;

  static List<ReelViewPoint> _deriveTotal(
    ReelViewSeries? followers,
    ReelViewSeries? nonFollowers,
  ) {
    if (followers == null ||
        !followers.isComplete ||
        nonFollowers == null ||
        !nonFollowers.isComplete) {
      return const [];
    }
    final first = followers.points;
    final second = nonFollowers.points;
    if (first.length != second.length ||
        first.indexed.any((entry) => entry.$2.date != second[entry.$1].date)) {
      return const [];
    }
    return List.unmodifiable([
      for (final (index, point) in first.indexed)
        ReelViewPoint(point.date, point.views + second[index].views),
    ]);
  }
}
