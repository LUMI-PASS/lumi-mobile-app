import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/common/router/deep_link_routes.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// The branch id a Lumi check-in QR names, or null for anything else.
String? checkinBranchIdOf(String raw) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null) return null;
  final target = DeepLinkRoutes.resolve(uri);
  if (target == null || target.key != 'checkin') return null;
  final id = target.id;
  return (id == null || id.isEmpty) ? null : id;
}

/// Scans a centre's printed Lumi QR and opens the check-in screen for it.
///
/// The poster encodes `https://mobile-api.lumipass.uz/share/checkin/<branchId>`
/// — the same link the phone's own camera opens through the universal link —
/// so the code is read with the deep-link parser rather than a second format.
@RoutePage()
class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;
  String? _lastRejected;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final code in capture.barcodes) {
      final raw = code.rawValue;
      if (raw == null || raw.isEmpty) continue;
      final branchId = checkinBranchIdOf(raw);
      if (branchId != null) {
        _handled = true;
        HapticFeedback.mediumImpact();
        context.router.replace(CheckinRoute(branchId: branchId));
        return;
      }
      // Say so once per code, not on every frame the same code stays in view.
      if (raw != _lastRejected) {
        _lastRejected = raw;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('checkin_not_lumi_qr'.tr())),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final window = 260.w;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _ScannerError(error: error),
          ),
          IgnorePointer(
            child: CustomPaint(
              painter: _WindowPainter(size: window, radius: 24.r),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.router.maybePop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      const Spacer(),
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: _controller,
                        builder: (context, state, _) {
                          if (state.torchState == TorchState.unavailable) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            onPressed: _controller.toggleTorch,
                            icon: Icon(
                              state.torchState == TorchState.on
                                  ? Icons.flash_on
                                  : Icons.flash_off,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  Text(
                    'checkin_scan_title'.tr(),
                    textAlign: TextAlign.center,
                    style: AppText.heading20.copyWith(color: Colors.white),
                  ),
                  8.verticalSpace,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      'checkin_scan_hint'.tr(),
                      textAlign: TextAlign.center,
                      style: AppText.regular14
                          .copyWith(color: Colors.white.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerError extends StatelessWidget {
  const _ScannerError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                denied ? Icons.no_photography_outlined : Icons.error_outline,
                color: Colors.white,
                size: 48.r,
              ),
              16.verticalSpace,
              Text(
                denied ? 'checkin_camera_denied'.tr() : 'checkin_failed'.tr(),
                textAlign: TextAlign.center,
                style: AppText.regular14.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dims everything but a rounded square in the middle, with a brand-purple
/// frame around it, so it is obvious where to put the code.
class _WindowPainter extends CustomPainter {
  _WindowPainter({required this.size, required this.radius});

  final double size;
  final double radius;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final rect = Rect.fromCenter(
      center: canvasSize.center(Offset.zero),
      width: size,
      height: size,
    );
    final window = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & canvasSize)
      ..addRRect(window);
    canvas.drawPath(dim, Paint()..color = Colors.black.withValues(alpha: 0.55));
    canvas.drawRRect(
      window,
      Paint()
        ..color = AppColors.brandPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_WindowPainter old) =>
      old.size != size || old.radius != radius;
}
