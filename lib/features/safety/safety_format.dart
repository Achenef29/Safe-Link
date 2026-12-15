String formatRemaining(DateTime endsAt) {
  final d = endsAt.difference(DateTime.now());
  if (d.isNegative) return 'Ended';
  if (d.inMinutes >= 60) {
    return '${d.inHours} h ${d.inMinutes % 60} min left';
  }
  if (d.inMinutes >= 1) return '${d.inMinutes} min left';
  return 'Less than a minute left';
}

String formatClock(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
