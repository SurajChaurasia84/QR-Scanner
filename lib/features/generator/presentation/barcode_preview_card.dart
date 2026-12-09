import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Live QR / 1D barcode preview card with PNG export to gallery and share.
class BarcodePreviewCard extends StatefulWidget {
  const BarcodePreviewCard({
    super.key,
    required this.data,
    required this.barcode,
    required this.formatLabel,
    this.isSquare = true,
    this.onExported,
  });

  final String data;
  final Barcode barcode;
  final String formatLabel;
  final bool isSquare;
  final VoidCallback? onExported;

  @override
  State<BarcodePreviewCard> createState() => _BarcodePreviewCardState();
}

class _BarcodePreviewCardState extends State<BarcodePreviewCard> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<Uint8List?> _capturePngBytes() async {
    final context = _boundaryKey.currentContext;
    if (context == null) return null;
    final boundary = context.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _saveToGallery() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final bytes = await _capturePngBytes();
      if (bytes == null) return;
      await Gal.putImageBytes(bytes);
      widget.onExported?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Saved PNG to gallery')),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not save image: $e')),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _sharePng() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final bytes = await _capturePngBytes();
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/qr_scanner_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      widget.onExported?.call();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not share image: $e')),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            RepaintBoundary(
              key: _boundaryKey,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: BarcodeWidget(
                  barcode: widget.barcode,
                  data: widget.data,
                  color: Colors.black,
                  backgroundColor: Colors.white,
                  width: widget.isSquare ? 210 : 280,
                  height: widget.isSquare ? 210 : 120,
                  drawText: !widget.isSquare,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.formatLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isExporting ? null : _saveToGallery,
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Save PNG'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _isExporting ? null : _sharePng,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
