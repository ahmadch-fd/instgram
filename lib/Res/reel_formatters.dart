String formatReelViews(int count) {
  if (count < 1000) return count.toString();

  final (divisor, suffix) = count >= 1000000 ? (1000000, 'M') : (1000, 'K');
  final rounded = (count / divisor).toStringAsFixed(1);
  return rounded.endsWith('.0')
      ? '${rounded.substring(0, rounded.length - 2)}$suffix'
      : '$rounded$suffix';
}

String formatReelMetric(int? count) => count == null
    ? '—'
    : count.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (match) => '${match[1]},',
      );
