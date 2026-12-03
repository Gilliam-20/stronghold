/// Formatting helpers for counts and timestamps in the social UI.
class SocialFormat {
  SocialFormat._();

  /// 950 → "950", 12_400 → "12.4K", 1_250_000 → "1.2M".
  static String compact(int n) {
    if (n < 1000) return '$n';
    if (n < 1000000) {
      final v = n / 1000;
      return '${v >= 100 ? v.toStringAsFixed(0) : _trim(v.toStringAsFixed(1))}K';
    }
    return '${_trim((n / 1000000).toStringAsFixed(1))}M';
  }

  /// 1204 → "1,204".
  static String grouped(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// Short relative time: "now", "5m", "3h", "2d", "4w".
  static String ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'now';
    if (d.inHours < 1) return '${d.inMinutes}m';
    if (d.inDays < 1) return '${d.inHours}h';
    if (d.inDays < 7) return '${d.inDays}d';
    return '${d.inDays ~/ 7}w';
  }

  /// Long relative time for under posts: "5 minutes ago", "2 days ago".
  static String agoLong(DateTime t) {
    final d = DateTime.now().difference(t);
    String unit(int v, String u) => '$v $u${v == 1 ? '' : 's'} ago';
    if (d.inMinutes < 1) return 'Just now';
    if (d.inHours < 1) return unit(d.inMinutes, 'minute');
    if (d.inDays < 1) return unit(d.inHours, 'hour');
    if (d.inDays < 7) return unit(d.inDays, 'day');
    return unit(d.inDays ~/ 7, 'week');
  }

  static String _trim(String s) => s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}
