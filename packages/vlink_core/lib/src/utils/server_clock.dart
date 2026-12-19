/// Tracks estimated drift between server UTC time and the device clock.
///
/// Server timestamps (`expires_at`, `accepted_at`) drive countdown UI cleanly
/// even if the handset clock is skewed (Spec §6.11).
class ServerClock {
  Duration _offset = Duration.zero;

  Duration get offset => _offset;

  void updateFromServerUtc(DateTime serverUtc) {
    _offset = serverUtc.toUtc().difference(DateTime.now().toUtc());
  }

  DateTime nowUtc() => DateTime.now().toUtc().add(_offset);

  Duration remainingUntil(DateTime targetUtc) {
    final diff = targetUtc.toUtc().difference(nowUtc());
    return diff.isNegative ? Duration.zero : diff;
  }
}
