/// Content categories detected from scanned or created barcodes.
enum BarcodeContentType {
  url('URL'),
  text('Text'),
  wifi('Wi-Fi'),
  phone('Phone'),
  sms('SMS'),
  email('Email'),
  contact('Contact'),
  event('Calendar Event'),
  geo('Location'),
  product('Product'),
  isbn('ISBN');

  const BarcodeContentType(this.label);
  final String label;
}

/// Base class for parsed barcode payloads.
sealed class ParsedBarcode {
  const ParsedBarcode({
    required this.rawValue,
    required this.formatName,
    required this.type,
    required this.displayTitle,
    this.displaySubtitle,
  });

  final String rawValue;
  final String formatName;
  final BarcodeContentType type;
  final String displayTitle;
  final String? displaySubtitle;
}

final class ParsedUrl extends ParsedBarcode {
  const ParsedUrl({
    required super.rawValue,
    required super.formatName,
    required this.uri,
  }) : super(
          type: BarcodeContentType.url,
          displayTitle: rawValue,
        );

  final Uri uri;
}

final class ParsedText extends ParsedBarcode {
  const ParsedText({
    required super.rawValue,
    required super.formatName,
  }) : super(
          type: BarcodeContentType.text,
          displayTitle: rawValue,
        );
}

final class ParsedWifi extends ParsedBarcode {
  ParsedWifi({
    required super.rawValue,
    required super.formatName,
    required this.ssid,
    required this.password,
    required this.security,
    required this.hidden,
  }) : super(
          type: BarcodeContentType.wifi,
          displayTitle: ssid.isEmpty ? 'Wi-Fi Network' : ssid,
          displaySubtitle: security.isEmpty ? 'Open' : security,
        );

  final String ssid;
  final String password;
  final String security;
  final bool hidden;
}

final class ParsedPhone extends ParsedBarcode {
  const ParsedPhone({
    required super.rawValue,
    required super.formatName,
    required this.phoneNumber,
  }) : super(
          type: BarcodeContentType.phone,
          displayTitle: phoneNumber,
          displaySubtitle: 'Phone number',
        );

  final String phoneNumber;
}

final class ParsedSms extends ParsedBarcode {
  ParsedSms({
    required super.rawValue,
    required super.formatName,
    required this.phoneNumber,
    required this.message,
  }) : super(
          type: BarcodeContentType.sms,
          displayTitle: phoneNumber.isEmpty ? 'SMS Message' : phoneNumber,
          displaySubtitle: message.isEmpty ? null : message,
        );

  final String phoneNumber;
  final String message;
}

final class ParsedEmail extends ParsedBarcode {
  ParsedEmail({
    required super.rawValue,
    required super.formatName,
    required this.address,
    this.subject = '',
    this.body = '',
  }) : super(
          type: BarcodeContentType.email,
          displayTitle: address.isEmpty ? 'Email' : address,
          displaySubtitle: subject.isEmpty ? null : subject,
        );

  final String address;
  final String subject;
  final String body;
}

final class ParsedContact extends ParsedBarcode {
  ParsedContact({
    required super.rawValue,
    required super.formatName,
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.organization = '',
    this.title = '',
    this.address = '',
    this.website = '',
  }) : super(
          type: BarcodeContentType.contact,
          displayTitle: fullName.isEmpty ? 'Contact Card' : fullName,
          displaySubtitle: organization.isNotEmpty
              ? organization
              : (phone.isNotEmpty ? phone : (email.isNotEmpty ? email : null)),
        );

  final String fullName;
  final String phone;
  final String email;
  final String organization;
  final String title;
  final String address;
  final String website;
}

final class ParsedEvent extends ParsedBarcode {
  ParsedEvent({
    required super.rawValue,
    required super.formatName,
    required this.summary,
    this.startRaw = '',
    this.endRaw = '',
    this.location = '',
    this.description = '',
  }) : super(
          type: BarcodeContentType.event,
          displayTitle: summary.isEmpty ? 'Calendar Event' : summary,
          displaySubtitle: location.isNotEmpty
              ? location
              : (startRaw.isNotEmpty ? startRaw : null),
        );

  final String summary;
  final String startRaw;
  final String endRaw;
  final String location;
  final String description;
}

final class ParsedGeo extends ParsedBarcode {
  ParsedGeo({
    required super.rawValue,
    required super.formatName,
    required this.latitude,
    required this.longitude,
    this.query = '',
  }) : super(
          type: BarcodeContentType.geo,
          displayTitle: query.isNotEmpty ? query : '$latitude, $longitude',
          displaySubtitle: '$latitude, $longitude',
        );

  final double latitude;
  final double longitude;
  final String query;
}

final class ParsedProduct extends ParsedBarcode {
  const ParsedProduct({
    required super.rawValue,
    required super.formatName,
    required this.code,
  }) : super(
          type: BarcodeContentType.product,
          displayTitle: code,
          displaySubtitle: formatName,
        );

  final String code;
}

final class ParsedIsbn extends ParsedBarcode {
  const ParsedIsbn({
    required super.rawValue,
    required super.formatName,
    required this.isbn,
  }) : super(
          type: BarcodeContentType.isbn,
          displayTitle: isbn,
          displaySubtitle: 'Book ISBN',
        );

  final String isbn;
}
