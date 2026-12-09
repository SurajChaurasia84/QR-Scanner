import 'package:flutter_test/flutter_test.dart';
import 'package:qrscanner/features/generator/domain/barcode_encode_spec.dart';
import 'package:qrscanner/features/generator/domain/barcode_payload_encoder.dart';

void main() {
  group('BarcodePayloadEncoder QR encoders', () {
    test('encodes URL with https fallback', () {
      expect(BarcodePayloadEncoder.validateUrl('example.com'), isNull);
      expect(BarcodePayloadEncoder.encodeUrl('example.com'), 'https://example.com');
      expect(
        BarcodePayloadEncoder.encodeUrl('http://local.test'),
        'http://local.test',
      );
    });

    test('rejects invalid URL', () {
      expect(BarcodePayloadEncoder.validateUrl('not a url'), isNotNull);
      expect(BarcodePayloadEncoder.validateUrl(''), isNotNull);
    });

    test('encodes Wi-Fi with escaped characters', () {
      final encoded = BarcodePayloadEncoder.encodeWifi(
        ssid: 'Home;WiFi',
        password: r'p@ss:1\2',
        security: WifiSecurityType.wpa,
        hidden: true,
      );
      expect(encoded, r'WIFI:T:WPA;S:Home\;WiFi;P:p@ss\:1\\2;H:true;;');
    });

    test('allows open Wi-Fi without password', () {
      expect(
        BarcodePayloadEncoder.validateWifi(
          ssid: 'CafeGuest',
          password: '',
          security: WifiSecurityType.nopass,
        ),
        isNull,
      );
    });

    test('encodes SMS and Email', () {
      expect(
        BarcodePayloadEncoder.encodeSms(phone: '+1555', message: 'Hi'),
        'smsto:+1555:Hi',
      );
      expect(
        BarcodePayloadEncoder.encodeEmail(
          address: 'a@b.com',
          subject: 'Hello',
          body: 'World',
        ),
        'mailto:a@b.com?subject=Hello&body=World',
      );
    });

    test('encodes vCard contact and iCal event', () {
      final vcard = BarcodePayloadEncoder.encodeContact(
        fullName: 'Grace Hopper',
        phone: '+15550000',
        email: 'grace@example.com',
      );
      expect(vcard, contains('BEGIN:VCARD'));
      expect(vcard, contains('FN:Grace Hopper'));
      expect(vcard, contains('END:VCARD'));

      final event = BarcodePayloadEncoder.encodeEvent(
        summary: 'Launch',
        start: DateTime(2026, 12, 10, 9, 30),
        end: DateTime(2026, 12, 10, 10, 30),
        location: 'HQ',
      );
      expect(event, contains('BEGIN:VEVENT'));
      expect(event, contains('SUMMARY:Launch'));
      expect(event, contains('DTSTART:20261210T093000'));
      expect(event, contains('LOCATION:HQ'));
    });

    test('validates and encodes geo location', () {
      expect(
        BarcodePayloadEncoder.validateLocation(
          latitude: '95',
          longitude: '0',
        ),
        isNotNull,
      );
      expect(
        BarcodePayloadEncoder.encodeLocation(
          latitude: '37.4220',
          longitude: '-122.0841',
          label: 'Office',
        ),
        'geo:37.4220,-122.0841?q=Office',
      );
    });
  });

  group('BarcodePayloadEncoder 1D validators', () {
    test('computes and validates EAN-13 check digit', () {
      final from12 = BarcodePayloadEncoder.validateAndNormalize1D(
        OneDBarcodeKind.ean13,
        '978030640615',
      );
      expect(from12.error, isNull);
      expect(from12.normalized, '9780306406157');

      final invalid13 = BarcodePayloadEncoder.validateAndNormalize1D(
        OneDBarcodeKind.ean13,
        '9780306406150',
      );
      expect(invalid13.error, isNotNull);
    });

    test('computes and validates EAN-8 check digit', () {
      final from7 = BarcodePayloadEncoder.validateAndNormalize1D(
        OneDBarcodeKind.ean8,
        '9638507',
      );
      expect(from7.error, isNull);
      expect(from7.normalized, '96385074');
    });

    test('computes and validates UPC-A check digit', () {
      final from11 = BarcodePayloadEncoder.validateAndNormalize1D(
        OneDBarcodeKind.upcA,
        '03600029145',
      );
      expect(from11.error, isNull);
      expect(from11.normalized, '036000291452');
    });

    test('validates Code 128 and Code 39', () {
      expect(
        BarcodePayloadEncoder.validateAndNormalize1D(
          OneDBarcodeKind.code128,
          'ABC-123',
        ).error,
        isNull,
      );
      expect(
        BarcodePayloadEncoder.validateAndNormalize1D(
          OneDBarcodeKind.code39,
          'item-42',
        ),
        (error: null, normalized: 'ITEM-42'),
      );
      expect(
        BarcodePayloadEncoder.validateAndNormalize1D(
          OneDBarcodeKind.code39,
          'bad@char',
        ).error,
        isNotNull,
      );
    });
  });
}
