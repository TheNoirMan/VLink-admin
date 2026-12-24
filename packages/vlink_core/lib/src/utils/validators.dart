/// Shared input validation and normalization utilities.
class VLinkValidators {
  const VLinkValidators._();

  static final RegExp _indianMobileRegex = RegExp(r'^[6-9]\d{9}$');

  /// Normalizes an Indian mobile number input by stripping `+91`, leading `0`,
  /// spaces, and hyphens.
  static String normalizeIndianPhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (digits.startsWith('+91')) {
      digits = digits.substring(3);
    } else if (digits.startsWith('91') && digits.length == 12) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// Returns true when [raw] normalizes to a valid 10-digit Indian mobile.
  static bool isValidIndianPhone(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    return _indianMobileRegex.hasMatch(normalizeIndianPhone(raw));
  }

  static bool isValidName(String? raw) => (raw?.trim().length ?? 0) >= 2;
}
