import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/router.dart';
import '../../../core/services/action_launcher_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../history/data/history_repository.dart';
import '../../result/domain/barcode_content_parser.dart';
import '../../result/domain/parsed_barcode.dart';
import '../../result/presentation/result_screen.dart';
import '../../settings/data/settings_repository.dart';
import '../application/scanner_controller.dart';
import 'camera_permission_view.dart';
import 'scan_overlay.dart';

/// Live camera QR & barcode scanner screen.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with WidgetsBindingObserver {
  static const Duration _idleTimeout = Duration(seconds: 20);
  static const MethodChannel _shareChannel = MethodChannel(
    'com.lumencode.qrscanner/share',
  );

  late final MobileScannerController _scannerController;
  final ScanSessionGuard _guard = ScanSessionGuard();
  Timer? _idleTimer;
  double _zoomFactor = 0.0;
  bool _isNavigating = false;
  bool _isTimedOut = false;

  bool get _isTabActive => ref.read(activeTabIndexProvider) == 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      autoStart: true,
    );
    _shareChannel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedImage' && call.arguments is String) {
        await _analyzeImagePath(call.arguments as String);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialSharedImage();
    });
    if (_isTabActive) {
      _startIdleTimer();
    }
  }

  Future<void> _checkInitialSharedImage() async {
    try {
      final path = await _shareChannel.invokeMethod<String>(
        'getInitialSharedImage',
      );
      if (path != null && path.isNotEmpty) {
        await _analyzeImagePath(path);
      }
    } catch (_) {
      // Channel unavailable on non-Android platforms.
    }
  }

  void _startIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(_idleTimeout, _handleIdleTimeout);
  }

  void _cancelIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = null;
  }

  Future<void> _handleIdleTimeout() async {
    if (!mounted || _isNavigating || !_isTabActive) return;
    await _scannerController.setZoomScale(0.0);
    await _scannerController.stop();
    if (!mounted) return;
    setState(() {
      _isTimedOut = true;
      _zoomFactor = 0.0;
    });
  }

  Future<void> _resumeScanning() async {
    if (!mounted) return;
    if (_isTimedOut || _zoomFactor != 0.0) {
      setState(() {
        _isTimedOut = false;
        _zoomFactor = 0.0;
      });
    }
    if (!_scannerController.value.isRunning) {
      await _scannerController.start();
    }
    if (_scannerController.value.isRunning) {
      await _scannerController.setZoomScale(0.0);
    }
    if (mounted && _isTabActive && !_isNavigating) {
      _startIdleTimer();
    }
  }

  Future<void> _pauseForTabSwitch() async {
    _cancelIdleTimer();
    await _scannerController.stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_scannerController.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.resumed:
        if (_isTabActive && !_isNavigating && !_isTimedOut) {
          _resumeScanning();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _cancelIdleTimer();
        _scannerController.stop();
    }
  }

  @override
  void dispose() {
    _cancelIdleTimer();
    WidgetsBinding.instance.removeObserver(this);
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleBarcodeCapture(BarcodeCapture capture) async {
    if (!mounted || _isNavigating || !_isTabActive) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      if (!_guard.shouldProcess(raw)) continue;

      final formatName = formatDisplayName(barcode.format);
      await _openResult(rawValue: raw, formatName: formatName);
      break;
    }
  }

  Future<void> _openResult({
    required String rawValue,
    required String formatName,
  }) async {
    _cancelIdleTimer();
    _guard.setBusy(true);
    _isNavigating = true;

    try {
      final settings = await ref.read(settingsRepositoryProvider).getSettings();
      await FeedbackService.triggerScanFeedback(
        vibrate: settings.vibrateOnScan,
      );

      if (settings.autoCopy && mounted) {
        await ActionLauncherService.copyToClipboard(
          context,
          rawValue,
          label: 'Auto-copied to clipboard',
        );
      }

      int? historyId;
      if (settings.saveHistory) {
        historyId = await ref.read(historyRepositoryProvider).saveEntry(
              rawValue: rawValue,
              formatName: formatName,
              source: 'scanned',
            );
      }

      if (!mounted) return;

      if (settings.autoOpenLinks) {
        final parsed = BarcodeContentParser.parse(
          rawValue,
          formatName: formatName,
        );
        if (parsed is ParsedUrl) {
          await ActionLauncherService.launchExternalUri(context, parsed.uri);
          return;
        }
      }

      await context.push(
        '/result',
        extra: ResultRouteArgs(
          rawValue: rawValue,
          formatName: formatName,
          historyId: historyId,
          isFavorite: false,
        ),
      );
    } finally {
      _isNavigating = false;
      _guard.reset();
      if (mounted && _isTabActive && !_isTimedOut) {
        if (!_scannerController.value.isRunning) {
          await _scannerController.start();
        }
        _startIdleTimer();
      }
    }
  }

  Future<void> _scanFromGallery() async {
    _cancelIdleTimer();
    try {
      final capture = await pickAndAnalyzeGalleryImage(_scannerController);
      await _handleImageCaptureResult(capture);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not analyze selected image.')),
        );
    }
  }

  Future<void> _analyzeImagePath(String path) async {
    _cancelIdleTimer();
    try {
      final capture = await _scannerController.analyzeImage(path);
      await _handleImageCaptureResult(capture);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not analyze shared image.')),
        );
    }
  }

  Future<void> _handleImageCaptureResult(BarcodeCapture? capture) async {
    if (!mounted) return;
    if (capture == null || capture.barcodes.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('No QR code or barcode found in that image.'),
          ),
        );
      if (_isTabActive && !_isTimedOut) {
        _startIdleTimer();
      }
      return;
    }
    final first = capture.barcodes.first;
    final raw = first.rawValue;
    if (raw == null || raw.isEmpty) return;
    await _openResult(
      rawValue: raw,
      formatName: formatDisplayName(first.format),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(activeTabIndexProvider, (previous, next) {
      if (next == 0 && previous != 0 && !_isNavigating) {
        _resumeScanning();
      } else if (next != 0 && previous == 0) {
        _pauseForTabSwitch();
      }
    });
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Scan'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _handleBarcodeCapture,
            errorBuilder: (context, error) {
              if (error.errorCode == MobileScannerErrorCode.permissionDenied) {
                return CameraPermissionView(
                  onRetry: () => _scannerController.start(),
                  onScanFromGallery: _scanFromGallery,
                );
              }
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    error.errorDetails?.message ??
                        'Camera unavailable (${error.errorCode.name}).',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
          IgnorePointer(
            child: ScanOverlay(
              scanBoxSize:
                  (MediaQuery.sizeOf(context).width * 0.78).clamp(260.0, 320.0),
              animate: !_isTimedOut &&
                  !_isNavigating &&
                  ref.watch(activeTabIndexProvider) == 0,
            ),
          ),
          if (_isTimedOut)
            Container(
              color: Colors.black.withValues(alpha: 0.65),
              alignment: Alignment.center,
              padding: const EdgeInsets.only(bottom: 88),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.white70,
                    size: 52,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No code found',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap Scan below to start again',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isTimedOut) ...[
                  Text(
                    'Point camera at a QR code or barcode',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      shadows: const [
                        Shadow(blurRadius: 6, color: Colors.black54),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    if (_isTimedOut)
                      _ScannerActionButton(
                        icon: Icons.qr_code_scanner_rounded,
                        label: 'Scan',
                        isActive: true,
                        onTap: _resumeScanning,
                      )
                    else ...[
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: _scannerController,
                        builder: (context, state, _) {
                          final torchOn = state.torchState == TorchState.on;
                          final torchUnavailable =
                              state.torchState == TorchState.unavailable;
                          return _ScannerActionButton(
                            icon: torchOn
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            label: torchOn ? 'Flash On' : 'Flash',
                            isActive: torchOn,
                            onTap: torchUnavailable
                                ? null
                                : () => _scannerController.toggleTorch(),
                          );
                        },
                      ),
                      _ScannerActionButton(
                        icon: Icons.cameraswitch_rounded,
                        label: 'Flip',
                        onTap: () => _scannerController.switchCamera(),
                      ),
                    ],
                    _ScannerActionButton(
                      icon: Icons.photo_library_outlined,
                      label: _isTimedOut ? 'Upload from gallery' : 'Gallery',
                      onTap: _scanFromGallery,
                    ),
                  ],
                ),
                if (!_isTimedOut) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.zoom_out_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                        Expanded(
                          child: Slider(
                            value: _zoomFactor,
                            min: 0.0,
                            max: 1.0,
                            onChanged: (value) {
                              setState(() => _zoomFactor = value);
                              _scannerController.setZoomScale(value);
                            },
                          ),
                        ),
                        const Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerActionButton extends StatelessWidget {
  const _ScannerActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isActive
        ? colorScheme.primary
        : Colors.black.withValues(alpha: 0.6);
    final fgColor = isActive ? colorScheme.onPrimary : Colors.white;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: onTap == null ? Colors.white38 : fgColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: onTap == null ? Colors.white38 : fgColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
