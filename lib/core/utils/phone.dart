/// Turns a phone number as a customer in India types it into the E.164 form
/// the backend requires (`+919876543210`). Returns null if it isn't a number
/// we can dial.
///
/// Accepted: `9876543210`, `98765 43210`, `98765-43210`, `09876543210`,
/// `919876543210`, `+91 98765 43210`, and any other `+<country><number>`.
String? toE164India(String? input) {
  final raw = (input ?? '').trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('+')) {
    final e164 = '+${raw.substring(1).replaceAll(RegExp(r'\D'), '')}';
    return RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(e164) ? e164 : null;
  }
  final d = raw.replaceAll(RegExp(r'\D'), '');
  final mobile = RegExp(r'^[6-9]\d{9}$');
  if (mobile.hasMatch(d)) return '+91$d';
  if (d.length == 11 && d.startsWith('0') && mobile.hasMatch(d.substring(1))) {
    return '+91${d.substring(1)}';
  }
  if (d.length == 12 && d.startsWith('91') && mobile.hasMatch(d.substring(2))) {
    return '+$d';
  }
  return null;
}
