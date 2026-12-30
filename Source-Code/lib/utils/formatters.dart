/// Formatting helpers for SafeDeaf Alert displays.
String formatAlertTimestamp(DateTime dt) {
  final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  final day = dt.day.toString().padLeft(2, '0');
  final month = dt.month.toString().padLeft(2, '0');
  return '$day/$month/${dt.year}  •  $hour:$min $period';
}

String formatPercent(double normalized) {
  return '${(normalized.clamp(0.0, 1.0) * 100).round()}%';
}

String formatFrequencyHz(double hz) {
  if (hz <= 0) return '-- Hz';
  return '${hz.round()} Hz';
}
