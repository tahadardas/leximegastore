/// Generates positive 31-bit notification identifiers for Android.
///
/// Android replaces an existing notification when a new notification uses the
/// same identifier. The generator therefore guarantees uniqueness for
/// consecutive calls, even when they happen during the same clock tick.
class NotificationIdGenerator {
  static const int _maxId = 0x7fffffff;

  int _lastId = 0;

  int next({DateTime? now}) {
    var candidate = (now ?? DateTime.now()).microsecondsSinceEpoch & _maxId;
    if (candidate == 0) {
      candidate = 1;
    }
    if (candidate == _lastId) {
      candidate = candidate == _maxId ? 1 : candidate + 1;
    }
    _lastId = candidate;
    return candidate;
  }
}
