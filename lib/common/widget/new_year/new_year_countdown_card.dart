import 'dart:math' as math;
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/new_year/snowfall_overlay.dart';

/// "Yangi yilga qoldi": days, hours, minutes and seconds to local midnight of
/// January 1, on the phone's own clock. In January it greets instead.
///
/// Shown only while Remote Config `new_year_enabled` is on.
class NewYearCountdownCard extends StatelessWidget {
  const NewYearCountdownCard({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: SnowfallOverlay.enabled,
      builder: (context, on, _) => on
          ? Padding(padding: padding, child: const _Countdown())
          : const SizedBox.shrink(),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown();

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown>
    with SingleTickerProviderStateMixin {
  late final Timer _timer;
  late final AnimationController _secondsController;
  late final Animation<double> _secondsOpacity;

  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _secondsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1,
    );
    _secondsOpacity = _secondsController.drive(
      Tween<double>(
        begin: 0.80,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (now.month != DateTime.january &&
          now.second != _now.second &&
          !MediaQuery.disableAnimationsOf(context)) {
        _secondsController.forward(from: 0);
      }
      setState(() => _now = now);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _secondsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In January the year has already turned: greet instead of counting.
    final arrived = _now.month == DateTime.january;
    final year = arrived ? _now.year : _now.year + 1;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: SizedBox(
        // A slim strip, not a second hero: it sits in the feed under the
        // categories, where a full-height slide read as a double banner.
        height: 82.h,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.newYear),
          child: Stack(
            children: [
              Positioned(
                right: -24.w,
                bottom: -46.h,
                child: _Disc(size: 104.w, opacity: 0.14),
              ),
              Positioned(
                right: 70.w,
                top: -30.h,
                child: _Disc(size: 56.w, opacity: 0.10),
              ),
              const Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _SkyPainter()),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          EdgeInsetsDirectional.fromSTEB(16.w, 10.h, 12.w, 7.h),
                      child: LayoutBuilder(
                        builder: (context, constraints) => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  arrived
                                      ? 'new_year_greeting'.tr()
                                      : 'new_year_countdown_title'
                                          .tr(args: ['$year']),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.semibold15.copyWith(
                                    color: AppColors.onBrand,
                                    height: 1.1,
                                  ),
                                ),
                                6.verticalSpace,
                                if (arrived)
                                  Text(
                                    'new_year_greeting_sub'.tr(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.regular12.copyWith(
                                      color: AppColors.onBrand,
                                    ),
                                  )
                                else
                                  _Tiles(
                                    left: DateTime(year).difference(_now),
                                    secondsOpacity:
                                        MediaQuery.disableAnimationsOf(context)
                                            ? null
                                            : _secondsOpacity,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // A fixed, narrow slot: the tree is tall and thin, and a share
                  // of the width left a gap between the tiles and it.
                  SizedBox(
                    width: 64.w,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(0, 4.h, 12.w, 0),
                      child: Assets.images.newYearTree.image(
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.left, required this.secondsOpacity});

  final Duration left;
  final Animation<double>? secondsOpacity;

  static String _two(int value) => value.toString().padLeft(2, '0');

  BoxDecoration _tileDecoration(Color color) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.newYearNight.withValues(alpha: 0.22),
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final dayTint = Color.alphaBlend(
      AppColors.newYearGold.withValues(alpha: 0.23),
      AppColors.white,
    );
    final divider = Container(
      width: 1.w,
      height: 20.h,
      color: AppColors.newYearNight.withValues(alpha: 0.12),
    );

    return SizedBox(
      height: 40.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 10,
            child: _SnowCapped(
              seed: 1,
              child: DecoratedBox(
                decoration: _tileDecoration(dayTint),
                child: _Tile(
                  value: '${left.inDays}',
                  label: 'new_year_days'.tr(),
                  primary: true,
                ),
              ),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            flex: 27,
            child: _SnowCapped(
              seed: 2,
              child: DecoratedBox(
                decoration: _tileDecoration(AppColors.white),
                child: Row(
                  children: [
                    Expanded(
                      child: _Tile(
                        value: _two(left.inHours % 24),
                        label: 'new_year_hours'.tr(),
                      ),
                    ),
                    divider,
                    Expanded(
                      child: _Tile(
                        value: _two(left.inMinutes % 60),
                        label: 'new_year_minutes'.tr(),
                      ),
                    ),
                    divider,
                    Expanded(
                      child: _Tile(
                        value: _two(left.inSeconds % 60),
                        label: 'new_year_seconds'.tr(),
                        opacity: secondsOpacity,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.label,
    this.primary = false,
    this.opacity,
  });

  final String value;
  final String label;
  final bool primary;
  final Animation<double>? opacity;

  @override
  Widget build(BuildContext context) {
    final number = Text(
      value,
      style: (primary ? AppText.bold18 : AppText.semibold15).copyWith(
        color: AppColors.newYearNight,
        height: 1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final animation = opacity;

    return Padding(
      // Extra room on top for the snow cap's drips.
      padding: EdgeInsets.fromLTRB(3.w, 6.h, 3.w, 2.h),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: animation == null
                  ? number
                  : RepaintBoundary(
                      child: FadeTransition(opacity: animation, child: number),
                    ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppText.medium10.copyWith(
                  color: AppColors.newYearNight,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A fluffy snow cap sitting on [child]'s top edge: it rises a little above
/// the tile, as snow piles up, and drips a few points down over it. The same
/// caps as on the New Year app icon's letters, so the two read as one set.
class _SnowCapped extends StatelessWidget {
  const _SnowCapped({required this.child, required this.seed});

  final Widget child;

  /// Varies the drips between tiles, so two caps are never identical.
  final int seed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: child),
        Positioned(
          left: -1.w,
          right: -1.w,
          top: -4.h,
          height: 11.h,
          child: IgnorePointer(
            child: CustomPaint(painter: _SnowCapPainter(seed)),
          ),
        ),
      ],
    );
  }
}

class _SnowCapPainter extends CustomPainter {
  const _SnowCapPainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final base = h * 0.6; // where the cap meets the tile, before drips
    final r = math.Random(seed);

    // Lumpy top: a row of soft bumps.
    final bump = h * 0.42;
    final count = math.max(3, (w / (bump * 2.6)).round());
    final step = w / count;
    final path = Path()..moveTo(0, base);
    path.quadraticBezierTo(0, bump * 0.9, step * 0.25, bump * 0.75);
    for (var i = 0; i < count; i++) {
      final x0 = step * i + step * 0.25;
      final x1 = math.min(w - step * 0.25, x0 + step);
      final lift = bump * (0.55 + r.nextDouble() * 0.45);
      path.quadraticBezierTo(
          (x0 + x1) / 2, bump * 0.75 - lift, x1, bump * 0.75);
    }
    path.quadraticBezierTo(w, bump * 0.9, w, base);

    // Bottom edge, right to left, with a few drips hanging over the tile.
    const seg = 9.0;
    final segs = math.max(2, (w / seg).floor());
    final sw = w / segs;
    for (var i = segs; i > 0; i--) {
      final x0 = sw * i;
      final x1 = sw * (i - 1);
      final drip = i != segs && i != 1 && r.nextDouble() < 0.35;
      path.quadraticBezierTo(
        (x0 + x1) / 2,
        drip ? h + h * 0.25 : base + h * 0.12,
        x1,
        base,
      );
    }
    path.close();

    // A faint violet shadow under it, so white snow still shows on the
    // white panel.
    canvas.drawPath(
      path.shift(const Offset(0, 1.2)),
      Paint()
        ..color = AppColors.newYearNight.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    canvas.drawPath(path, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(_SnowCapPainter oldDelegate) => oldDelegate.seed != seed;
}

/// A translucent white circle. Decoration only.
class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.onBrand.withValues(alpha: opacity),
      ),
    );
  }
}

/// The garland stays above the copy, with a pair of stars beside the tree.
class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sag = 17.h;
    final wire = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size.width / 2, sag, size.width, 0);
    canvas.drawPath(
      wire,
      Paint()
        ..color = AppColors.onBrand.withValues(alpha: 0.27)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.r,
    );

    final bulb = Paint();
    for (var i = 1; i <= 7; i++) {
      final x = i / 8;
      final center = Offset(size.width * x, 2 * sag * x * (1 - x) + 1.5.r);
      final color = i.isEven ? AppColors.newYearGold : AppColors.onBrand;
      canvas.drawCircle(
        center,
        3.r,
        bulb..color = color.withValues(alpha: 0.17),
      );
      canvas.drawCircle(
        center,
        1.45.r,
        bulb..color = color.withValues(alpha: 0.9),
      );
    }

    _SparklePainter.draw(
      canvas,
      Offset(size.width * 0.93, 29.h),
      5.r,
      AppColors.newYearGold,
    );
    _SparklePainter.draw(
      canvas,
      Offset(size.width * 0.86, 21.h),
      2.5.r,
      AppColors.onBrand,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}

/// The Lumi sparkle, filling its box.
class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  static void draw(Canvas canvas, Offset c, double r, Color color) {
    final w = r * 0.16;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + w, c.dy - w, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + w, c.dy + w, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - w, c.dy + w, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - w, c.dy - w, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) =>
      draw(canvas, size.center(Offset.zero), size.shortestSide / 2, color);

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}
