import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/data/service/remote_config_service.dart';

/// Lumi's New Year snow: soft dots and six-armed flakes, with a few gold
/// four-point sparkles (the one over the "i" in the logo) twinkling as they
/// fall among them.
///
/// Ported from Wisdom's overlay and built to stay cheap on weak phones: the
/// three shapes are drawn once into a small sprite image, every frame stamps
/// all flakes from it in one batched draw (`drawRawAtlas`), nothing is
/// allocated per frame, and the picture is redrawn at most 30 times a second.
///
/// Shown only while Remote Config `new_year_enabled` is true. Never takes
/// touches, and stops when the OS asks for reduced motion.
class SnowfallOverlay extends StatelessWidget {
  const SnowfallOverlay({super.key, this.flakeCount = 56});

  final int flakeCount;

  /// The live switch every New Year piece listens to.
  static ValueListenable<bool> get enabled =>
      RemoteConfigService.instance.newYearEnabled;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: enabled,
      builder: (context, on, _) {
        if (!on || MediaQuery.of(context).disableAnimations) {
          return const SizedBox.shrink();
        }
        return IgnorePointer(
          child: RepaintBoundary(child: _Snowfall(flakeCount: flakeCount)),
        );
      },
    );
  }
}

/// Puts [SnowfallOverlay] behind [child], filling it. The snow shows through
/// wherever the page is see-through: between cards, around the header.
class NewYearSnowBackdrop extends StatelessWidget {
  const NewYearSnowBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: SnowfallOverlay()),
        child,
      ],
    );
  }
}

class _Snowfall extends StatefulWidget {
  const _Snowfall({required this.flakeCount});

  final int flakeCount;

  @override
  State<_Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<_Snowfall>
    with SingleTickerProviderStateMixin {
  static const _frameMicros = 33333; // ≤ 30 fps

  final _random = math.Random();
  final _time = ValueNotifier<double>(0);
  late final List<_Flake> _flakes;
  late final Ticker _ticker;
  ui.Image? _sprite;
  int _lastMicros = -_frameMicros;

  @override
  void initState() {
    super.initState();
    _flakes = List.generate(widget.flakeCount, (_) => _Flake.random(_random));
    _buildSprite();
    // TickerMode mutes this ticker while its tab is not the visible one.
    _ticker = createTicker((elapsed) {
      final micros = elapsed.inMicroseconds;
      if (micros - _lastMicros < _frameMicros) return;
      _lastMicros = micros;
      _time.value = micros / Duration.microsecondsPerSecond;
    })
      ..start();
  }

  Future<void> _buildSprite() async {
    final image = await _SnowSprite.render();
    if (!mounted) {
      image.dispose();
      return;
    }
    setState(() => _sprite = image);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _sprite?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sprite = _sprite;
    if (sprite == null) return const SizedBox.expand();
    return CustomPaint(
      size: Size.infinite,
      painter: _SnowPainter(
        flakes: _flakes,
        time: _time,
        sprite: sprite,
        snow: context.colors.snowFlake,
      ),
    );
  }
}

enum _Shape { dot, crystal, sparkle }

/// The three shapes in one white image, a cell each; the painter tints them
/// per flake (snow role or gold) with `BlendMode.modulate`.
class _SnowSprite {
  static const cell = 128.0;
  static const dotRadius = 28.0;
  static const arm = 52.0;

  static Rect rect(_Shape s) => Rect.fromLTWH(cell * s.index, 0, cell, cell);

  static Future<ui.Image> render() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const c = cell / 2;
    final white = Paint()..color = AppColors.white;

    canvas.drawCircle(const Offset(c, c), dotRadius, white);

    canvas
      ..save()
      ..translate(cell + c, c)
      ..scale(arm)
      ..drawPath(
        _crystalPath(),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 10 / arm
          ..color = AppColors.white,
      )
      ..restore();

    canvas
      ..save()
      ..translate(cell * 2 + c, c)
      ..scale(arm)
      ..drawPath(_sparklePath(), white)
      ..restore();

    final picture = recorder.endRecording();
    return picture
        .toImage((cell * 3).toInt(), cell.toInt())
        .whenComplete(picture.dispose);
  }

  /// Six arms of length 1, each with two pairs of side branches.
  static Path _crystalPath() {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      final dir = Offset(math.cos(a), math.sin(a));
      path
        ..moveTo(0, 0)
        ..lineTo(dir.dx, dir.dy);
      for (final (at, len) in [(0.45, 0.3), (0.72, 0.2)]) {
        final base = dir * at;
        for (final side in [-1.0, 1.0]) {
          final b = a + side * math.pi / 4;
          path
            ..moveTo(base.dx, base.dy)
            ..lineTo(base.dx + math.cos(b) * len, base.dy + math.sin(b) * len);
        }
      }
    }
    return path;
  }

  /// The Lumi sparkle: four points with concave sides, radius 1.
  static Path _sparklePath() {
    const waist = 0.16;
    final path = Path()..moveTo(0, -1);
    for (final (tip, ctl) in [
      (const Offset(1, 0), const Offset(waist, -waist)),
      (const Offset(0, 1), const Offset(waist, waist)),
      (const Offset(-1, 0), const Offset(-waist, waist)),
      (const Offset(0, -1), const Offset(-waist, -waist)),
    ]) {
      path.quadraticBezierTo(ctl.dx, ctl.dy, tip.dx, tip.dy);
    }
    return path..close();
  }
}

/// One flake. Positions are fractions of the screen, so a rotation or a
/// resize needs no reset; each loops from above the top to below the bottom
/// on its own period.
class _Flake {
  _Flake.random(math.Random r)
      : x = r.nextDouble(),
        phase = r.nextDouble(),
        shape = switch (r.nextDouble()) {
          < 0.12 => _Shape.sparkle,
          < 0.40 => _Shape.crystal,
          _ => _Shape.dot,
        },
        size = r.nextDouble(),
        spin = (r.nextBool() ? 1 : -1) * (0.12 + r.nextDouble() * 0.3),
        fallSeconds = 10 + r.nextDouble() * 10,
        swayPx = 6 + r.nextDouble() * 16,
        swaySpeed = 0.4 + r.nextDouble() * 0.8,
        twinkle = 1.2 + r.nextDouble() * 1.6,
        opacity = 0.5 + r.nextDouble() * 0.45;

  final double x;
  final double phase;
  final _Shape shape;

  /// 0..1, mapped to a pixel size per shape.
  final double size;

  /// Turns per second, either way (crystals only).
  final double spin;
  final double fallSeconds;
  final double swayPx;
  final double swaySpeed;

  /// Twinkles per second (sparkles only).
  final double twinkle;
  final double opacity;

  double get scale => switch (shape) {
        _Shape.dot => (1.4 + size * 2.4) / _SnowSprite.dotRadius,
        _Shape.crystal => (5 + size * 5) / _SnowSprite.arm,
        _Shape.sparkle => (4 + size * 4) / _SnowSprite.arm,
      };
}

class _SnowPainter extends CustomPainter {
  _SnowPainter({
    required this.flakes,
    required this.time,
    required this.sprite,
    required this.snow,
  })  : _transforms = Float32List(flakes.length * 4),
        _rects = Float32List(flakes.length * 4),
        _colors = Int32List(flakes.length),
        super(repaint: time) {
    for (var i = 0; i < flakes.length; i++) {
      final r = _SnowSprite.rect(flakes[i].shape);
      _rects
        ..[i * 4] = r.left
        ..[i * 4 + 1] = r.top
        ..[i * 4 + 2] = r.right
        ..[i * 4 + 3] = r.bottom;
    }
  }

  final List<_Flake> flakes;
  final ValueNotifier<double> time;
  final ui.Image sprite;
  final Color snow;

  final Float32List _transforms;
  final Float32List _rects;
  final Int32List _colors;
  final _paint = Paint()..filterQuality = FilterQuality.low;

  static int _argb(Color c, double opacity) =>
      ((255 * opacity).round().clamp(0, 255) << 24) |
      (c.toARGB32() & 0x00FFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final travel = size.height + 30;
    const anchor = _SnowSprite.cell / 2;
    for (var i = 0; i < flakes.length; i++) {
      final f = flakes[i];
      final progress = (t / f.fallSeconds + f.phase) % 1.0;
      final y = progress * travel - 15;
      final x = f.x * size.width +
          math.sin((t * f.swaySpeed + f.phase) * 2 * math.pi) * f.swayPx;

      var scale = f.scale;
      var angle = 0.0;
      var opacity = f.opacity;
      final Color color;
      switch (f.shape) {
        case _Shape.dot:
          color = snow;
        case _Shape.crystal:
          color = snow;
          angle = (t * f.spin + f.phase) * 2 * math.pi;
        case _Shape.sparkle:
          color = AppColors.newYearGold;
          // Twinkle: swell and brighten, then settle.
          final k =
              0.5 + 0.5 * math.sin((t * f.twinkle + f.phase) * 2 * math.pi);
          scale *= 0.7 + 0.45 * k;
          opacity = 0.55 + 0.45 * k;
      }

      final scos = math.cos(angle) * scale;
      final ssin = math.sin(angle) * scale;
      _transforms
        ..[i * 4] = scos
        ..[i * 4 + 1] = ssin
        ..[i * 4 + 2] = x - scos * anchor + ssin * anchor
        ..[i * 4 + 3] = y - ssin * anchor - scos * anchor;
      _colors[i] = _argb(color, opacity);
    }
    canvas.drawRawAtlas(
      sprite,
      _transforms,
      _rects,
      _colors,
      BlendMode.modulate,
      null,
      _paint,
    );
  }

  @override
  bool shouldRepaint(_SnowPainter oldDelegate) =>
      oldDelegate.flakes != flakes ||
      oldDelegate.sprite != sprite ||
      oldDelegate.snow != snow;
}
