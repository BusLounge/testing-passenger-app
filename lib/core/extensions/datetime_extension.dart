import '../utils/date_utils.dart' as date_utils;

/// Extension methods for DateTime
extension DateTimeExtension on DateTime {
  /// Format time as HH:MM:SS
  String get formattedTime => date_utils.DateUtils.formatTime(this);

  /// Format date as DD/MM/YYYY
  String get formattedDate => date_utils.DateUtils.formatDate(this);

  /// Format date and time as DD/MM/YYYY HH:MM:SS
  String get formattedDateTime => date_utils.DateUtils.formatDateTime(this);

  /// Get time since this DateTime in human-readable format
  String get timeSince => date_utils.DateUtils.getTimeSinceLastSeen(this);

  /// Check if this DateTime is recent based on threshold
  bool isRecent(Duration threshold) =>
      date_utils.DateUtils.isRecent(this, threshold);

  /// Check if this DateTime is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if this DateTime is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Get the start of day (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Get the end of day (23:59:59.999)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Check if this DateTime is in the same day as another DateTime
  bool isSameDayAs(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
