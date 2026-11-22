/// True when [current] is an older version than [minimum].
///
/// Compares dotted numeric versions (`1.0.4`, `1.2`), ignoring any `+build`
/// or `-suffix`. Missing parts count as 0. A version that can't be parsed
/// never blocks the user (returns false).
bool isVersionBelow(String current, String minimum) {
  List<int>? parse(String v) {
    final core = v.trim().split(RegExp(r'[+\-\s]')).first;
    if (core.isEmpty) return null;
    final parts = <int>[];
    for (final p in core.split('.')) {
      final n = int.tryParse(p);
      if (n == null) return null;
      parts.add(n);
    }
    return parts;
  }

  final a = parse(current);
  final b = parse(minimum);
  if (a == null || b == null) return false;
  final len = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x < y;
  }
  return false;
}
