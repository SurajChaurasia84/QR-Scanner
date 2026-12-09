/// Supported QR payload types for creation.
enum QrContentKind {
  text('Text'),
  url('URL'),
  wifi('Wi-Fi'),
  phone('Phone'),
  sms('SMS'),
  email('Email'),
  contact('Contact'),
  event('Event'),
  location('Location');

  const QrContentKind(this.label);
  final String label;
}

/// Supported 1D barcode symbologies for creation.
enum OneDBarcodeKind {
  ean13('EAN-13', '12 or 13 digits (13th is check digit)'),
  ean8('EAN-8', '7 or 8 digits (8th is check digit)'),
  upcA('UPC-A', '11 or 12 digits (12th is check digit)'),
  code128('Code 128', 'Any standard ASCII text'),
  code39('Code 39', 'A-Z, 0-9, space, and - . \$ / + %');

  const OneDBarcodeKind(this.label, this.hint);
  final String label;
  final String hint;
}

enum WifiSecurityType {
  wpa('WPA'),
  wep('WEP'),
  nopass('nopass');

  const WifiSecurityType(this.code);
  final String code;

  String get label => switch (this) {
        WifiSecurityType.wpa => 'WPA/WPA2',
        WifiSecurityType.wep => 'WEP',
        WifiSecurityType.nopass => 'None (Open)',
      };
}
