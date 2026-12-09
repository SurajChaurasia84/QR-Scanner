import 'package:flutter_test/flutter_test.dart';
import 'package:qrscanner/features/result/domain/barcode_content_parser.dart';
import 'package:qrscanner/features/result/domain/parsed_barcode.dart';

void main() {
  group('BarcodeContentParser', () {
    test('parses HTTPS URL', () {
      final result = BarcodeContentParser.parse('https://example.com/path?a=1');
      expect(result, isA<ParsedUrl>());
      final url = result as ParsedUrl;
      expect(url.uri.host, 'example.com');
      expect(url.uri.path, '/path');
    });

    test('parses www. URL with https scheme', () {
      final result = BarcodeContentParser.parse('www.flutter.dev');
      expect(result, isA<ParsedUrl>());
      expect((result as ParsedUrl).uri.toString(), 'https://www.flutter.dev');
    });

    test('parses UPI / GPay deep link URL', () {
      final result = BarcodeContentParser.parse(
        'upi://pay?pa=shop@okaxis&pn=Shop&cu=INR',
      );
      expect(result, isA<ParsedUrl>());
      final url = result as ParsedUrl;
      expect(url.uri.scheme, 'upi');
      expect(url.uri.host, 'pay');
      expect(url.uri.queryParameters['pa'], 'shop@okaxis');
    });

    test('parses Wi-Fi payload with escaped characters', () {
      final result = BarcodeContentParser.parse(
        r'WIFI:T:WPA;S:My\;Home\:Net;P:pass\\word\;1;H:true;;',
      );
      expect(result, isA<ParsedWifi>());
      final wifi = result as ParsedWifi;
      expect(wifi.security, 'WPA');
      expect(wifi.ssid, 'My;Home:Net');
      expect(wifi.password, r'pass\word;1');
      expect(wifi.hidden, isTrue);
    });

    test('parses tel: phone payload', () {
      final result = BarcodeContentParser.parse('tel:+15551234567');
      expect(result, isA<ParsedPhone>());
      expect((result as ParsedPhone).phoneNumber, '+15551234567');
    });

    test('parses smsto: SMS payload with body', () {
      final result = BarcodeContentParser.parse('SMSTO:+15551234567:Hello there');
      expect(result, isA<ParsedSms>());
      final sms = result as ParsedSms;
      expect(sms.phoneNumber, '+15551234567');
      expect(sms.message, 'Hello there');
    });

    test('parses mailto: email payload', () {
      final result = BarcodeContentParser.parse(
        'mailto:user@example.com?subject=Hi&body=Test%20body',
      );
      expect(result, isA<ParsedEmail>());
      final email = result as ParsedEmail;
      expect(email.address, 'user@example.com');
      expect(email.subject, 'Hi');
      expect(email.body, 'Test body');
    });

    test('parses MATMSG: email payload', () {
      final result = BarcodeContentParser.parse(
        'MATMSG:TO:a@b.com;SUB:Hello;BODY:World;;',
      );
      expect(result, isA<ParsedEmail>());
      final email = result as ParsedEmail;
      expect(email.address, 'a@b.com');
      expect(email.subject, 'Hello');
      expect(email.body, 'World');
    });

    test('parses vCard contact payload', () {
      final result = BarcodeContentParser.parse(
        'BEGIN:VCARD\nVERSION:3.0\nFN:Ada Lovelace\nORG:Analytical Engine\nTEL:+1234567\nEMAIL:ada@example.com\nEND:VCARD',
      );
      expect(result, isA<ParsedContact>());
      final contact = result as ParsedContact;
      expect(contact.fullName, 'Ada Lovelace');
      expect(contact.organization, 'Analytical Engine');
      expect(contact.phone, '+1234567');
      expect(contact.email, 'ada@example.com');
    });

    test('parses VEVENT calendar payload', () {
      final result = BarcodeContentParser.parse(
        'BEGIN:VEVENT\nSUMMARY:Design Sync\nDTSTART:20261210T100000\nDTEND:20261210T110000\nLOCATION:Room 42\nEND:VEVENT',
      );
      expect(result, isA<ParsedEvent>());
      final event = result as ParsedEvent;
      expect(event.summary, 'Design Sync');
      expect(event.startRaw, '20261210T100000');
      expect(event.endRaw, '20261210T110000');
      expect(event.location, 'Room 42');
    });

    test('parses geo: location payload', () {
      final result = BarcodeContentParser.parse(
        'geo:37.4220,-122.0841?q=Googleplex',
      );
      expect(result, isA<ParsedGeo>());
      final geo = result as ParsedGeo;
      expect(geo.latitude, closeTo(37.4220, 0.0001));
      expect(geo.longitude, closeTo(-122.0841, 0.0001));
      expect(geo.query, 'Googleplex');
    });

    test('parses valid 978 ISBN-13', () {
      final result = BarcodeContentParser.parse(
        '9780306406157',
        formatName: 'EAN-13',
      );
      expect(result, isA<ParsedIsbn>());
      expect((result as ParsedIsbn).isbn, '9780306406157');
    });

    test('parses retail product barcode', () {
      final result = BarcodeContentParser.parse(
        '4006381333931',
        formatName: 'EAN-13',
      );
      expect(result, isA<ParsedProduct>());
      expect((result as ParsedProduct).code, '4006381333931');
    });

    test('falls back to plain text', () {
      final result = BarcodeContentParser.parse('Just a random note 123');
      expect(result, isA<ParsedText>());
      expect(result.rawValue, 'Just a random note 123');
    });
  });
}
