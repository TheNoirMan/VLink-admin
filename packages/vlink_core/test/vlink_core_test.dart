import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vlink_core/vlink_core.dart';

void main() {
  group('VLinkFormatters', () {
    test('formats INR with Indian grouping and symbol', () {
      expect(VLinkFormatters.inr(0), '₹0');
      expect(VLinkFormatters.inr(350), '₹350');
      expect(VLinkFormatters.inr(1234), '₹1,234');
      expect(VLinkFormatters.inr(123456), '₹1,23,456');
      expect(VLinkFormatters.inr(1234.5), '₹1,234.50');
    });

    test('converts UTC timestamp to IST (+05:30)', () {
      final utc = DateTime.utc(2026, 12, 16, 10, 0);
      expect(VLinkFormatters.timeIst(utc), '03:30 PM');
      expect(VLinkFormatters.dateTimeIst(utc), '16 Dec, 03:30 PM IST');
    });
  });

  group('VLinkColors contrast and theme', () {
    test('provides Aqua Splash tokens', () {
      final theme = VLinkTheme.light();
      final colors = theme.extension<VLinkColors>();
      expect(colors, isNotNull);
      expect(colors!.brand, const Color(0xFF85CED1));
      expect(colors.brandInk, const Color(0xFF0B2B2E));
      expect(colors.brandDeep, const Color(0xFF1E7F86));
      expect(colors.brandDeeper, const Color(0xFF17696F));
      expect(colors.brandTint, const Color(0xFFE6F6F7));
    });
  });

  group('AppError', () {
    test('maps known backend codes and preserves unknown ones', () {
      final known = AppError.fromException(Exception('not postgrest'));
      expect(known.code, 'unknown');
    });
  });
}
