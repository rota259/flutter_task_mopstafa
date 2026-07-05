/// Formats a number of seconds as a compact "Xh Ym" (or "Ym" under an hour)
/// string. Shared by the driver home counter summary and the history screens.
String formatHoursMinutes(int seconds) {
  if (seconds < 0) seconds = 0;
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}
