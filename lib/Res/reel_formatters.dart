String formatCompactCount(int count) {
  if (count < 0) return '-${formatCompactCount(-count)}';
  if (count < 1000) return count.toString();

  const tiers = <(int, String)>[(1000, 'K'), (1000000, 'M'), (1000000000, 'B')];

  for (var i = 0; i < tiers.length; i++) {
    final (divisor, suffix) = tiers[i];
    final tenths = (count * 10 / divisor).round();
    if (tenths >= 10000 && i + 1 < tiers.length) {
      continue;
    }
    final whole = tenths ~/ 10;
    final decimal = tenths % 10;
    return decimal == 0 ? '$whole$suffix' : '$whole.$decimal$suffix';
  }
  return count.toString();
}

String formatReelViews(int count) => formatCompactCount(count);

String formatReelMetric(int? count) => count == null
    ? '—'
    : count.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (match) => '${match[1]},',
      );
