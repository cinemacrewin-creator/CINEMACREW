abstract final class Fmt {
  static String ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    if (d.inDays < 7) return '${d.inDays}d ago';
    if (d.inDays < 30) return '${d.inDays ~/ 7}w ago';
    return '${d.inDays ~/ 30}mo ago';
  }

  /// Timecode HH:MM:SS:FF at the given frame rate.
  static String timecode(double seconds, {int fps = 24}) {
    final s = seconds.floor();
    final f = ((seconds - s) * fps).floor();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(s ~/ 3600)}:${two(s ~/ 60 % 60)}:${two(s % 60)}:${two(f)}';
  }

  static String duration(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// "Sat, 23 Nov"
  static String date(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

  /// "23 Nov"
  static String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  /// "6:00 PM"
  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// Deadline countdown label and whether it should read as urgent.
  static (String, bool) deadline(DateTime d) {
    final now = DateTime.now();
    if (d.isBefore(now)) return ('Closed', false);
    final days = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days == 0) return ('Closes today', true);
    if (days == 1) return ('Closes tomorrow', true);
    if (days <= 3) return ('Closes in $days days', true);
    return ('Closes in $days days', false);
  }

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
