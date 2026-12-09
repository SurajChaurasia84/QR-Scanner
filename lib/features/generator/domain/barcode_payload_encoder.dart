import 'barcode_encode_spec.dart';

/// Pure-Dart payload encoders and validators for QR and 1D barcodes.
abstract final class BarcodePayloadEncoder {
  static String encodeText(String text) => text.trim();

  static String? validateText(String text) {
    if (text.trim().isEmpty) return 'Enter some text to encode.';
    return null;
  }

  static String encodeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  static String? validateUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Enter a URL.';
    if (trimmed.contains(' ')) return 'URLs cannot contain spaces.';
    final normalized = encodeUrl(trimmed);
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasAuthority || !uri.host.contains('.')) {
      return 'Enter a valid URL (e.g. https://example.com).';
    }
    return null;
  }

  static String encodeWifi({
    required String ssid,
    required String password,
    required WifiSecurityType security,
    bool hidden = false,
  }) {
    final escapedSsid = _escapeWifi(ssid.trim());
    final escapedPass =
        security == WifiSecurityType.nopass ? '' : _escapeWifi(password);
    return 'WIFI:T:${security.code};S:$escapedSsid;P:$escapedPass;H:$hidden;;';
  }

  static String? validateWifi({
    required String ssid,
    required String password,
    required WifiSecurityType security,
  }) {
    if (ssid.trim().isEmpty) return 'Network name (SSID) is required.';
    if (security != WifiSecurityType.nopass && password.isEmpty) {
      return 'Password is required for ${security.label} networks.';
    }
    return null;
  }

  static String _escapeWifi(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll(';', r'\;')
        .replaceAll(':', r'\:')
        .replaceAll(',', r'\,');
  }

  static String encodePhone(String phone) => 'tel:${phone.trim()}';

  static String? validatePhone(String phone) {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return 'Enter a phone number.';
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 3) return 'Enter a valid phone number.';
    return null;
  }

  static String encodeSms({required String phone, String message = ''}) {
    final p = phone.trim();
    final m = message.trim();
    return m.isEmpty ? 'smsto:$p' : 'smsto:$p:$m';
  }

  static String encodeEmail({
    required String address,
    String subject = '',
    String body = '',
  }) {
    final addr = address.trim();
    final params = <String, String>{};
    if (subject.trim().isNotEmpty) params['subject'] = subject.trim();
    if (body.trim().isNotEmpty) params['body'] = body.trim();
    return Uri(
      scheme: 'mailto',
      path: addr,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  static String? validateEmail(String address) {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return 'Enter an email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String encodeContact({
    required String fullName,
    String phone = '',
    String email = '',
    String organization = '',
    String website = '',
  }) {
    final lines = <String>[
      'BEGIN:VCARD',
      'VERSION:3.0',
      'FN:${_escapeVCard(fullName.trim())}',
    ];
    if (organization.trim().isNotEmpty) {
      lines.add('ORG:${_escapeVCard(organization.trim())}');
    }
    if (phone.trim().isNotEmpty) {
      lines.add('TEL:${phone.trim()}');
    }
    if (email.trim().isNotEmpty) {
      lines.add('EMAIL:${email.trim()}');
    }
    if (website.trim().isNotEmpty) {
      lines.add('URL:${website.trim()}');
    }
    lines.add('END:VCARD');
    return lines.join('\n');
  }

  static String? validateContact(String fullName) {
    if (fullName.trim().isEmpty) return 'Contact name is required.';
    return null;
  }

  static String encodeEvent({
    required String summary,
    required DateTime start,
    required DateTime end,
    String location = '',
    String description = '',
  }) {
    final lines = <String>[
      'BEGIN:VEVENT',
      'SUMMARY:${_escapeVCard(summary.trim())}',
      'DTSTART:${_formatIcalDateTime(start)}',
      'DTEND:${_formatIcalDateTime(end)}',
    ];
    if (location.trim().isNotEmpty) {
      lines.add('LOCATION:${_escapeVCard(location.trim())}');
    }
    if (description.trim().isNotEmpty) {
      lines.add('DESCRIPTION:${_escapeVCard(description.trim())}');
    }
    lines.add('END:VEVENT');
    return lines.join('\n');
  }

  static String? validateEvent({
    required String summary,
    required DateTime start,
    required DateTime end,
  }) {
    if (summary.trim().isEmpty) return 'Event title is required.';
    if (end.isBefore(start)) return 'End time must be after start time.';
    return null;
  }

  static String encodeLocation({
    required String latitude,
    required String longitude,
    String label = '',
  }) {
    final lat = latitude.trim();
    final lng = longitude.trim();
    final q = label.trim();
    if (q.isEmpty) return 'geo:$lat,$lng';
    return 'geo:$lat,$lng?q=${Uri.encodeComponent(q)}';
  }

  static String? validateLocation({
    required String latitude,
    required String longitude,
  }) {
    final lat = double.tryParse(latitude.trim());
    final lng = double.tryParse(longitude.trim());
    if (lat == null || lat < -90 || lat > 90) {
      return 'Latitude must be between -90 and 90.';
    }
    if (lng == null || lng < -180 || lng > 180) {
      return 'Longitude must be between -180 and 180.';
    }
    return null;
  }

  static String _escapeVCard(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll(',', r'\,')
        .replaceAll(';', r'\;')
        .replaceAll('\n', r'\n');
  }

  static String _formatIcalDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y$m${d}T$h${min}00';
  }

  /// Validates and normalizes 1D barcode data (computing check digits where applicable).
  static ({String? error, String normalized}) validateAndNormalize1D(
    OneDBarcodeKind kind,
    String raw,
  ) {
    final trimmed = raw.trim();
    switch (kind) {
      case OneDBarcodeKind.ean13:
        if (!RegExp(r'^\d{12,13}$').hasMatch(trimmed)) {
          return (
            error: 'EAN-13 requires 12 or 13 digits.',
            normalized: trimmed,
          );
        }
        final expected = _ean13CheckDigit(trimmed.substring(0, 12));
        if (trimmed.length == 12) {
          return (error: null, normalized: '$trimmed$expected');
        }
        if (int.parse(trimmed[12]) != expected) {
          return (
            error: 'Invalid EAN-13 check digit (expected $expected).',
            normalized: trimmed,
          );
        }
        return (error: null, normalized: trimmed);

      case OneDBarcodeKind.ean8:
        if (!RegExp(r'^\d{7,8}$').hasMatch(trimmed)) {
          return (
            error: 'EAN-8 requires 7 or 8 digits.',
            normalized: trimmed,
          );
        }
        final expected = _ean8CheckDigit(trimmed.substring(0, 7));
        if (trimmed.length == 7) {
          return (error: null, normalized: '$trimmed$expected');
        }
        if (int.parse(trimmed[7]) != expected) {
          return (
            error: 'Invalid EAN-8 check digit (expected $expected).',
            normalized: trimmed,
          );
        }
        return (error: null, normalized: trimmed);

      case OneDBarcodeKind.upcA:
        if (!RegExp(r'^\d{11,12}$').hasMatch(trimmed)) {
          return (
            error: 'UPC-A requires 11 or 12 digits.',
            normalized: trimmed,
          );
        }
        final expected = _upcACheckDigit(trimmed.substring(0, 11));
        if (trimmed.length == 11) {
          return (error: null, normalized: '$trimmed$expected');
        }
        if (int.parse(trimmed[11]) != expected) {
          return (
            error: 'Invalid UPC-A check digit (expected $expected).',
            normalized: trimmed,
          );
        }
        return (error: null, normalized: trimmed);

      case OneDBarcodeKind.code128:
        if (trimmed.isEmpty) {
          return (error: 'Enter text for Code 128.', normalized: trimmed);
        }
        final isAscii = trimmed.codeUnits.every((c) => c >= 32 && c <= 126);
        if (!isAscii) {
          return (
            error: 'Code 128 supports printable ASCII characters only.',
            normalized: trimmed,
          );
        }
        return (error: null, normalized: trimmed);

      case OneDBarcodeKind.code39:
        final upper = trimmed.toUpperCase();
        if (upper.isEmpty) {
          return (error: 'Enter text for Code 39.', normalized: upper);
        }
        if (!RegExp(r'^[0-9A-Z\-. $/+%]+$').hasMatch(upper)) {
          return (
            error: 'Code 39 allows A-Z, 0-9, space, and - . \$ / + %.',
            normalized: upper,
          );
        }
        return (error: null, normalized: upper);
    }
  }

  static int _ean13CheckDigit(String first12) {
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = int.parse(first12[i]);
      sum += i.isEven ? d : d * 3;
    }
    return (10 - (sum % 10)) % 10;
  }

  static int _ean8CheckDigit(String first7) {
    var sum = 0;
    for (var i = 0; i < 7; i++) {
      final d = int.parse(first7[i]);
      sum += i.isEven ? d * 3 : d;
    }
    return (10 - (sum % 10)) % 10;
  }

  static int _upcACheckDigit(String first11) {
    var sum = 0;
    for (var i = 0; i < 11; i++) {
      final d = int.parse(first11[i]);
      sum += i.isEven ? d * 3 : d;
    }
    return (10 - (sum % 10)) % 10;
  }
}
