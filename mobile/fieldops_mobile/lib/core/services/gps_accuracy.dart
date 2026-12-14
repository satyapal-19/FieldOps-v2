/// The GPS accuracy (metres) to send with a location, or null when it is unknown.
///
/// Android reports 0 when a fix has no accuracy, which would read as perfect. The server
/// takes 0 to 100,000 m and refuses the whole report otherwise, so a very coarse fix is
/// capped: an odd reading must never cost a worker their task update.
double? sendableAccuracy(double? metres) {
  if (metres == null || !metres.isFinite || metres <= 0) return null;
  return metres > 100000 ? 100000 : metres;
}
