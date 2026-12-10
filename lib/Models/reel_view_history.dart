final class ReelViewPoint {
  const ReelViewPoint(this.date, this.views);

  final DateTime date;
  final int views;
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
