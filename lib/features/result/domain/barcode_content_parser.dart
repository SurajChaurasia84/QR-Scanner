import 'parsed_barcode.dart';

/// Pure-Dart parser for QR and 1D barcode payloads.
abstract final class BarcodeContentParser {
  static const Set<String> _retailFormats = {
    'ean13',
    'ean-13',
    'ean8',
    'ean-8',
    'upca',
    'upc-a',
    'upce',
    'upc-e',
  };

  static ParsedBarcode parse(
    String rawValue, {
    String formatName = 'QR Code',
  }) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) {
      return ParsedText(rawValue: rawValue, formatName: formatName);
    }

    final upper = trimmed.toUpperCase();

    if (upper.startsWith('WIFI:')) {
      return _parseWifi(trimmed, formatName);
    }
    if (upper.startsWith('BEGIN:VCARD')) {
      return _parseVCard(trimmed, formatName);
    }
    if (upper.startsWith('BEGIN:VEVENT') ||
        (upper.startsWith('BEGIN:VCALENDAR') && upper.contains('BEGIN:VEVENT'))) {
      return _parseEvent(trimmed, formatName);
    }
    if (upper.startsWith('GEO:')) {
      final geo = _parseGeo(trimmed, formatName);
      if (geo != null) return geo;
    }
    if (upper.startsWith('MAILTO:')) {
      return _parseMailto(trimmed, formatName);
    }
    if (upper.startsWith('MATMSG:')) {
      return _parseMatmsg(trimmed, formatName);
    }
    if (upper.startsWith('SMSTO:') || upper.startsWith('SMS:')) {
      return _parseSms(trimmed, formatName);
    }
    if (upper.startsWith('TEL:')) {
      return ParsedPhone(
        rawValue: trimmed,
        formatName: formatName,
        phoneNumber: trimmed.substring(4).trim(),
      );
    }

    // URL detection (explicit http/https or www.)
    final url = _parseUrl(trimmed, formatName);
    if (url != null) return url;

    // ISBN detection (explicit ISBN prefix or valid 978/979 EAN-13)
    final isbn = _parseIsbn(trimmed, formatName);
    if (isbn != null) return isbn;

    // Retail product barcode detection
    final normalizedFormat = formatName.toLowerCase().replaceAll(' ', '');
    if (_retailFormats.contains(normalizedFormat) &&
        RegExp(r'^\d{8,14}$').hasMatch(trimmed)) {
      return ParsedProduct(
        rawValue: trimmed,
        formatName: formatName,
        code: trimmed,
      );
    }

    // Standalone phone number heuristic (e.g., +1-555-123-4567)
    if (RegExp(r'^\+?[\d\s\-()]{7,20}$').hasMatch(trimmed) &&
        !_retailFormats.contains(normalizedFormat)) {
      final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
      if (digitsOnly.length >= 7 && digitsOnly.length <= 15) {
        return ParsedPhone(
          rawValue: trimmed,
          formatName: formatName,
          phoneNumber: trimmed,
        );
      }
    }

    return ParsedText(rawValue: rawValue, formatName: formatName);
  }

  static ParsedWifi _parseWifi(String raw, String formatName) {
    final body = raw.substring(5);
    final fields = _splitEscapedWifiFields(body);
    var ssid = '';
    var password = '';
    var security = '';
    var hidden = false;

    for (final field in fields) {
      final idx = field.indexOf(':');
      if (idx <= 0) continue;
      final key = field.substring(0, idx).toUpperCase();
      final value = _unescapeWifiValue(field.substring(idx + 1));
      switch (key) {
        case 'S':
          ssid = value;
        case 'P':
          password = value;
        case 'T':
          security = value.toUpperCase();
        case 'H':
          hidden = value.toLowerCase() == 'true';
      }
    }

    return ParsedWifi(
      rawValue: raw,
      formatName: formatName,
      ssid: ssid,
      password: password,
      security: security,
      hidden: hidden,
    );
  }

  static List<String> _splitEscapedWifiFields(String input) {
    final fields = <String>[];
    final buffer = StringBuffer();
    var escaped = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (escaped) {
        buffer.write('\\$ch');
        escaped = false;
      } else if (ch == '\\') {
        escaped = true;
      } else if (ch == ';') {
        if (buffer.isNotEmpty) {
          fields.add(buffer.toString());
          buffer.clear();
        }
      } else {
        buffer.write(ch);
      }
    }
    if (buffer.isNotEmpty) {
      fields.add(buffer.toString());
    }
    return fields;
  }

  static String _unescapeWifiValue(String value) {
    return value
        .replaceAll(r'\;', ';')
        .replaceAll(r'\:', ':')
        .replaceAll(r'\,', ',')
        .replaceAll(r'\\', '\\');
  }

  static ParsedContact _parseVCard(String raw, String formatName) {
    final lines = _unfoldLines(raw);
    var fn = '';
    var n = '';
    var phone = '';
    var email = '';
    var org = '';
    var title = '';
    var adr = '';
    var url = '';

    for (final line in lines) {
      final colonIdx = line.indexOf(':');
      if (colonIdx <= 0) continue;
      final keyPart = line.substring(0, colonIdx).toUpperCase();
      final key = keyPart.split(';').first;
      final value = line.substring(colonIdx + 1).trim();

      switch (key) {
        case 'FN':
          fn = _unescapeVCard(value);
        case 'N':
          if (n.isEmpty) {
            final parts = value
                .split(';')
                .where((p) => p.trim().isNotEmpty)
                .toList();
            n = parts.reversed.join(' ').trim();
          }
        case 'TEL':
          if (phone.isEmpty) phone = value;
        case 'EMAIL':
          if (email.isEmpty) email = value;
        case 'ORG':
          if (org.isEmpty) org = _unescapeVCard(value.replaceAll(';', ' ').trim());
        case 'TITLE':
          if (title.isEmpty) title = _unescapeVCard(value);
        case 'ADR':
          if (adr.isEmpty) {
            adr = value
                .split(';')
                .where((p) => p.trim().isNotEmpty)
                .map(_unescapeVCard)
                .join(', ');
          }
        case 'URL':
          if (url.isEmpty) url = value;
      }
    }

    return ParsedContact(
      rawValue: raw,
      formatName: formatName,
      fullName: fn.isNotEmpty ? fn : n,
      phone: phone,
      email: email,
      organization: org,
      title: title,
      address: adr,
      website: url,
    );
  }

  static ParsedEvent _parseEvent(String raw, String formatName) {
    final lines = _unfoldLines(raw);
    var summary = '';
    var startRaw = '';
    var endRaw = '';
    var location = '';
    var description = '';

    for (final line in lines) {
      final colonIdx = line.indexOf(':');
      if (colonIdx <= 0) continue;
      final key = line.substring(0, colonIdx).toUpperCase().split(';').first;
      final value = _unescapeVCard(line.substring(colonIdx + 1).trim());

      switch (key) {
        case 'SUMMARY':
          summary = value;
        case 'DTSTART':
          startRaw = value;
        case 'DTEND':
          endRaw = value;
        case 'LOCATION':
          location = value;
        case 'DESCRIPTION':
          description = value;
      }
    }

    return ParsedEvent(
      rawValue: raw,
      formatName: formatName,
      summary: summary,
      startRaw: startRaw,
      endRaw: endRaw,
      location: location,
      description: description,
    );
  }

  static List<String> _unfoldLines(String raw) {
    final normalized = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rawLines = normalized.split('\n');
    final unfolded = <String>[];
    for (final line in rawLines) {
      if ((line.startsWith(' ') || line.startsWith('\t')) &&
          unfolded.isNotEmpty) {
        unfolded[unfolded.length - 1] += line.substring(1);
      } else {
        unfolded.add(line);
      }
    }
    return unfolded;
  }

  static String _unescapeVCard(String value) {
    return value
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\N', '\n')
        .replaceAll(r'\,', ',')
        .replaceAll(r'\;', ';')
        .replaceAll(r'\\', '\\');
  }

  static ParsedGeo? _parseGeo(String raw, String formatName) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    final coordsPart = uri.path.split(';').first;
    final parts = coordsPart.split(',');
    if (parts.length < 2) return null;
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    if (lat == null || lng == null) return null;
    return ParsedGeo(
      rawValue: raw,
      formatName: formatName,
      latitude: lat,
      longitude: lng,
      query: uri.queryParameters['q'] ?? '',
    );
  }

  static ParsedEmail _parseMailto(String raw, String formatName) {
    final uri = Uri.tryParse(raw);
    final address = uri?.path ?? raw.substring(7).split('?').first;
    return ParsedEmail(
      rawValue: raw,
      formatName: formatName,
      address: Uri.decodeComponent(address),
      subject: uri?.queryParameters['subject'] ?? '',
      body: uri?.queryParameters['body'] ?? '',
    );
  }

  static ParsedEmail _parseMatmsg(String raw, String formatName) {
    final body = raw.substring(7);
    var to = '';
    var sub = '';
    var msgBody = '';
    for (final part in body.split(';')) {
      final idx = part.indexOf(':');
      if (idx <= 0) continue;
      final key = part.substring(0, idx).toUpperCase();
      final val = part.substring(idx + 1);
      switch (key) {
        case 'TO':
          to = val;
        case 'SUB':
          sub = val;
        case 'BODY':
          msgBody = val;
      }
    }
    return ParsedEmail(
      rawValue: raw,
      formatName: formatName,
      address: to,
      subject: sub,
      body: msgBody,
    );
  }

  static ParsedSms _parseSms(String raw, String formatName) {
    final colonIdx = raw.indexOf(':');
    final rest = raw.substring(colonIdx + 1);
    final secondColon = rest.indexOf(':');
    if (secondColon >= 0) {
      return ParsedSms(
        rawValue: raw,
        formatName: formatName,
        phoneNumber: rest.substring(0, secondColon).trim(),
        message: rest.substring(secondColon + 1),
      );
    }
    final qIdx = rest.indexOf('?body=');
    if (qIdx >= 0) {
      return ParsedSms(
        rawValue: raw,
        formatName: formatName,
        phoneNumber: rest.substring(0, qIdx).trim(),
        message: Uri.decodeComponent(rest.substring(qIdx + 6)),
      );
    }
    return ParsedSms(
      rawValue: raw,
      formatName: formatName,
      phoneNumber: rest.trim(),
      message: '',
    );
  }

  static ParsedUrl? _parseUrl(String raw, String formatName) {
    final lower = raw.toLowerCase();
    String? candidate;
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      candidate = raw;
    } else if (lower.startsWith('www.') && !raw.contains(' ')) {
      candidate = 'https://$raw';
    } else if (RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://[^\s]+$').hasMatch(raw)) {
      candidate = raw;
    }
    if (candidate == null) return null;
    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.scheme.isEmpty) return null;
    final isWeb = uri.scheme == 'http' || uri.scheme == 'https';
    if (isWeb && (!uri.hasAuthority || uri.host.isEmpty)) return null;
    if (!isWeb && uri.host.isEmpty && uri.path.isEmpty) return null;
    return ParsedUrl(
      rawValue: raw,
      formatName: formatName,
      uri: uri,
    );
  }

  static ParsedIsbn? _parseIsbn(String raw, String formatName) {
    if (raw.toUpperCase().startsWith('ISBN:')) {
      final code = raw.substring(5).trim();
      if (code.isNotEmpty) {
        return ParsedIsbn(
          rawValue: raw,
          formatName: formatName,
          isbn: code,
        );
      }
    }
    if ((raw.startsWith('978') || raw.startsWith('979')) &&
        RegExp(r'^\d{13}$').hasMatch(raw) &&
        _isValidEan13(raw)) {
      return ParsedIsbn(
        rawValue: raw,
        formatName: formatName,
        isbn: raw,
      );
    }
    return null;
  }

  static bool _isValidEan13(String digits) {
    if (digits.length != 13) return false;
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = int.parse(digits[i]);
      sum += i.isEven ? d : d * 3;
    }
    final check = (10 - (sum % 10)) % 10;
    return check == int.parse(digits[12]);
  }
}
