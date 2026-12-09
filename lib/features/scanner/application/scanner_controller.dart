import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Coordinates duplicate-detection filtering and gallery image scanning.
class ScanSessionGuard {
  ScanSessionGuard({this.cooldown = const Duration(milliseconds: 2500)});

  final Duration cooldown;
  String? _lastValue;
  DateTime? _lastDetectedAt;
  bool _isBusy = false;

  bool get isBusy => _isBusy;

  void setBusy(bool busy) {
    _isBusy = busy;
  }

  /// Returns true if [rawValue] should be processed, false if it is a duplicate.
  bool shouldProcess(String rawValue) {
    if (_isBusy) return false;
    final now = DateTime.now();
    if (_lastValue == rawValue &&
        _lastDetectedAt != null &&
        now.difference(_lastDetectedAt!) < cooldown) {
      return false;
    }
    _lastValue = rawValue;
    _lastDetectedAt = now;
    return true;
  }

  void reset() {
    _isBusy = false;
  }
}

/// Picks an image from the gallery and runs [MobileScannerController.analyzeImage].
Future<BarcodeCapture?> pickAndAnalyzeGalleryImage(
  MobileScannerController controller,
) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(source: ImageSource.gallery);
  if (picked == null) return null;
  return controller.analyzeImage(picked.path);
}

/// Maps [BarcodeFormat] to a clean human-readable label.
String formatDisplayName(BarcodeFormat format) {
  return switch (format) {
    BarcodeFormat.qrCode => 'QR Code',
    BarcodeFormat.ean13 => 'EAN-13',
    BarcodeFormat.ean8 => 'EAN-8',
    BarcodeFormat.upcA => 'UPC-A',
    BarcodeFormat.upcE => 'UPC-E',
    BarcodeFormat.code128 => 'Code 128',
    BarcodeFormat.code39 => 'Code 39',
    BarcodeFormat.code93 => 'Code 93',
    BarcodeFormat.codabar => 'Codabar',
    BarcodeFormat.itf14 => 'ITF-14',
    BarcodeFormat.dataMatrix => 'Data Matrix',
    BarcodeFormat.aztec => 'Aztec',
    BarcodeFormat.pdf417 => 'PDF417',
    _ => 'Barcode',
  };
}
