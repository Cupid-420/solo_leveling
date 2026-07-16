import 'dart:math';

/// Generates a short, practically-unique ID without needing the extra
/// `uuid` package. Good enough for a single-device local database;
/// if you move to Firestore, you'd normally let Firestore assign IDs
/// instead and could drop this file entirely.
class IdGenerator {
  static final Random _random = Random();

  static String generate() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart = _random.nextInt(1000000).toString().padLeft(6, '0');
    return '$timestamp$randomPart';
  }
}
