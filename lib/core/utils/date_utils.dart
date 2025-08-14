/// Utilities for date and time formatting
class DateUtils {
  /// Format a DateTime to HH:MM:SS format
  static String formatTime(DateTime dateTime) {
    return "${dateTime.hour.toString().padLeft(2, '0')}:"
        "${dateTime.minute.toString().padLeft(2, '0')}:"
        "${dateTime.second.toString().padLeft(2, '0')}";
  }

  /// Format a DateTime to DD/MM/YYYY format
  static String formatDate(DateTime dateTime) {
    return "${dateTime.day.toString().padLeft(2, '0')}/"
        "${dateTime.month.toString().padLeft(2, '0')}/"
        "${dateTime.year}";
  }

  /// Format a DateTime to DD/MM/YYYY HH:MM:SS format
  static String formatDateTime(DateTime dateTime) {
    return "${formatDate(dateTime)} ${formatTime(dateTime)}";
  }

  /// Get time since last seen in a human-readable format
  static String getTimeSinceLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final diff = now.difference(lastSeen);

    if (diff.inSeconds < 5) {
      return "Just now";
    } else if (diff.inSeconds < 60) {
      return "${diff.inSeconds}s ago";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes}m ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours}h ago";
    } else {
      return "${diff.inDays}d ago";
    }
  }

  /// Check if a DateTime is considered recent (within threshold)
  static bool isRecent(DateTime dateTime, Duration threshold) {
    return DateTime.now().difference(dateTime) <= threshold;
  }

  /// Get duration between two DateTime objects in human-readable format
  static String getDurationText(DateTime start, DateTime end) {
    final diff = end.difference(start);

    if (diff.inDays > 0) {
      return "${diff.inDays}d ${diff.inHours % 24}h";
    } else if (diff.inHours > 0) {
      return "${diff.inHours}h ${diff.inMinutes % 60}m";
    } else if (diff.inMinutes > 0) {
      return "${diff.inMinutes}m ${diff.inSeconds % 60}s";
    } else {
      return "${diff.inSeconds}s";
    }
  }
}
