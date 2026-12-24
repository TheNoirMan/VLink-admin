/// Small formatting helpers (no packages). In the real app use `intl`
/// (NumberFormat.currency(locale: 'en_IN', symbol: '₹')) and localised dates.

library;

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// 26 Oct 2026, 10:39 PM  (one date format everywhere; no seconds, no ISO strings)
String vDateTime(DateTime d) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${_months[d.month - 1]} ${d.year}, $h12:$mm $ap';
}

String vDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Indian digit grouping: 1,23,456
String vMoney(num value, {bool decimals = false}) {
  final neg = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals ? 2 : 0);
  final parts = fixed.split('.');
  final intPart = parts[0];
  String grouped;
  if (intPart.length <= 3) {
    grouped = intPart;
  } else {
    final last3 = intPart.substring(intPart.length - 3);
    var rest = intPart.substring(0, intPart.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    grouped = '${groups.join(',')},$last3';
  }
  final frac = parts.length > 1 ? '.${parts[1]}' : '';
  return '${neg ? '-' : ''}\u20B9$grouped$frac';
}
