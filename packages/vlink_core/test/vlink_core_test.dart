import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

  group('VLinkValidators', () {
    test('normalizes and validates Indian 10-digit mobile numbers', () {
      expect(
        VLinkValidators.normalizeIndianPhone('+91 98765-43210'),
        '9876543210',
      );
      expect(VLinkValidators.isValidIndianPhone('9876543210'), isTrue);
      expect(VLinkValidators.isValidIndianPhone('+91 9876543210'), isTrue);
      expect(VLinkValidators.isValidIndianPhone('1234567890'), isFalse);
      expect(VLinkValidators.isValidIndianPhone('98765'), isFalse);
      expect(VLinkValidators.isValidName('Kavin'), isTrue);
      expect(VLinkValidators.isValidName('A'), isFalse);
    });
  });

  group('LiveLocation', () {
    test('parses and rejects invalid Broadcast coordinates', () {
      final location = LiveLocation.tryParse({
        'lat': 13.0827,
        'lng': 80.2707,
        'heading': 90,
        'speed': 8.5,
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
      expect(location, isNotNull);
      expect(location!.point.lat, 13.0827);
      expect(location.heading, 90);
      expect(LiveLocation.tryParse({'lat': 95, 'lng': 80, 'ts': 1}), isNull);
    });
  });

  group('AppError & Profile', () {
    test('maps Appendix A backend error codes including price_out_of_band', () {
      final taken = AppError.fromException(
        const PostgrestException(message: 'job_already_taken'),
      );
      expect(taken.code, 'job_already_taken');
      expect(taken.isKnownBackendCode, isTrue);

      final outOfBand = AppError.fromException(
        const PostgrestException(
          message: 'price_out_of_band (allowed 100 to 400)',
        ),
      );
      expect(outOfBand.code, 'price_out_of_band');
      expect(outOfBand.extra, ' (allowed 100 to 400)');
    });

    test('Profile completeness requires name and 10-digit phone', () {
      const incomplete = Profile(
        id: 'u1',
        role: UserRole.customer,
        fullName: 'Ravi',
      );
      expect(incomplete.isComplete, isFalse);

      final complete = incomplete.copyWith(phone: '9876543210');
      expect(complete.isComplete, isTrue);
    });

    test('maps common email authentication failures to safe client codes', () {
      expect(
        AppError.fromException(
          AuthException('Invalid login credentials'),
        ).code,
        'wrong_password',
      );
      expect(
        AppError.fromException(
          AuthException('User already registered'),
        ).code,
        'email_already_registered',
      );
      expect(
        AppError.fromException(
          AuthException('Password should be at least 6 characters'),
        ).code,
        'weak_password',
      );
    });
  });

  group('Geo, AppSettings & ServerClock', () {
    test('parses GeoJSON, WKT, and PostGIS EWKB hex coordinates', () {
      expect(
        parseGeographyPoint({
          'type': 'Point',
          'coordinates': [79.9419, 12.9675],
        }),
        const GeoPoint(12.9675, 79.9419),
      );
      expect(
        parseGeographyPoint('SRID=4326;POINT(80.2707 13.0827)'),
        const GeoPoint(13.0827, 80.2707),
      );
      // ST_SetSRID(ST_MakePoint(80.0, 13.0), 4326) little-endian EWKB
      expect(
        parseGeographyPoint(
          '0101000020E610000000000000000054400000000000002A40',
        ),
        const GeoPoint(13.0, 80.0),
      );
    });

    test('computes Haversine and off-route distance accurately', () {
      const a = GeoPoint(13.0000, 80.0000);
      const b = GeoPoint(13.0000, 80.0010);
      final d = haversineMeters(a, b);
      expect(d, greaterThan(100));
      expect(d, lessThan(120));

      final offRoute = distanceToPolylineMeters(
        const GeoPoint(13.0015, 80.0005),
        const [a, b],
      );
      expect(offRoute, greaterThan(150));
    });

    test('estimates cancel fee within cap and tracks server clock drift', () {
      const settings = AppSettings(
        cancelFeeBase: 20,
        cancelFeePerKm: 5,
        cancelFeeCap: 80,
      );
      expect(settings.estimateCancelFee(distanceKm: 4), 40);
      expect(settings.estimateCancelFee(distanceKm: 30), 80);

      final clock = ServerClock();
      final target = DateTime.now().toUtc().add(const Duration(seconds: 60));
      expect(clock.remainingUntil(target).inSeconds, inInclusiveRange(58, 60));
    });
  });
}
