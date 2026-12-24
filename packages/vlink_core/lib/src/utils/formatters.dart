import 'package:intl/intl.dart';

/// Shared INR currency and IST date/time formatters.
class VLinkFormatters {
  const VLinkFormatters._();

  static final NumberFormat _inrWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats [amount] in INR using Indian digit grouping (e.g. `₹1,234`).
  static String inr(num amount) {
    final rounded = amount.roundToDouble();
    if ((amount - rounded).abs() < 0.005) {
      return _inrWhole.format(rounded);
    }
    return _inrPaise.format(amount);
  }

  /// Formats [paise] (1/100 INR) into INR currency string.
  static String inrFromPaise(int paise) => inr(paise / 100.0);

  /// Converts [utcOrLocal] to Indian Standard Time (UTC+05:30).
  static DateTime toIst(DateTime utcOrLocal) =>
      utcOrLocal.toUtc().add(const Duration(hours: 5, minutes: 30));

  /// Formats [dateTime] as `dd MMM, hh:mm a` in IST.
  static String dateTimeIst(DateTime dateTime) {
    final ist = toIst(dateTime);
    return '${DateFormat('dd MMM, hh:mm a').format(ist)} IST';
  }

  /// Formats [dateTime] as `hh:mm a` in IST.
  static String timeIst(DateTime dateTime) {
    final ist = toIst(dateTime);
    return DateFormat('hh:mm a').format(ist);
  }
}
