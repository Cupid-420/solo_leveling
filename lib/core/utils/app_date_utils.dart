import 'package:intl/intl.dart';

/// Centralizes date formatting so every part of the app agrees on
/// what "today's key" looks like (yyyy-MM-dd, used as a DB column and
/// as a Map key for calendar/streak lookups).
class AppDateUtils {
  static final DateFormat _keyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('EEEE, MMM d, yyyy');
  static final DateFormat _shortFormat = DateFormat('MMM d');

  static String todayKey() => _keyFormat.format(DateTime.now());

  static String keyFor(DateTime date) => _keyFormat.format(date);

  static DateTime parseKey(String key) => _keyFormat.parse(key);

  static String displayDate(DateTime date) => _displayFormat.format(date);

  static String shortDate(String key) => _shortFormat.format(parseKey(key));

  /// Number of whole days between two yyyy-MM-dd keys (b - a).
  static int daysBetween(String aKey, String bKey) {
    final a = parseKey(aKey);
    final b = parseKey(bKey);
    return b.difference(a).inDays;
  }
}
