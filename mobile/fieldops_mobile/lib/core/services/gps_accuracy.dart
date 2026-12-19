/// The GPS accuracy (metres) to send with a location, or null when it is unknown.
///
/// Android reports 0 when a fix has no accuracy, which would read as perfect. The server
/// takes 0 to 100,000 m and refuses the whole report otherwise, so a very coarse fix is
/// capped: an odd reading must never cost a worker their task update.
double? sendableAccuracy(double? metres) {
  if (metres == null || !metres.isFinite || metres <= 0) return null;
  return metres > 100000 ? 100000 : metres;
}

/// Live-tracking fixes worse than this are not recorded (the phone looks again instead).
const livePingMaxAccuracyM = 50.0;

/// How long one live ping waits for a fix within [livePingMaxAccuracyM] before giving up.
const livePingSearch = Duration(seconds: 60);

/// True when a live-tracking fix is good enough to record. An unknown accuracy (Android's 0)
/// does not count: a fix that cannot say how good it is could be far off.
bool livePingAccurate(double? metres) =>
    metres != null && metres.isFinite && metres > 0 && metres <= livePingMaxAccuracyM;
