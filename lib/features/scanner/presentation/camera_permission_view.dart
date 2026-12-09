import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state_view.dart';

/// Friendly screen shown when camera permission is denied or unavailable.
class CameraPermissionView extends StatelessWidget {
  const CameraPermissionView({
    super.key,
    required this.onRetry,
    required this.onScanFromGallery,
  });

  final VoidCallback onRetry;
  final VoidCallback onScanFromGallery;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.no_photography_outlined,
      title: 'Camera Permission Needed',
      message:
          'QR Scanner only uses the camera to scan codes live on your device. '
          'If you denied permission, enable Camera access in your device Settings '
          'or scan an image from your gallery.',
      action: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Camera Again'),
          ),
          OutlinedButton.icon(
            onPressed: onScanFromGallery,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Scan from Gallery'),
          ),
        ],
      ),
    );
  }
}
