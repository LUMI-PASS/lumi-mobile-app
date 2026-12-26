import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';

/// `23:59:07` — hours are not wrapped into days, so a longer window reads
/// `47:59:07`. Never below zero.
String formatCountdown(Duration left) {
  final s = left.isNegative ? 0 : left.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two(s ~/ 60 % 60)}:${two(s % 60)}';
}

/// The time left until [endsAt], ticking, on a pill of [color] over the
/// ticket. Only ever given a deadline the server really keeps.
class GiftCountdownPill extends StatefulWidget {
  const GiftCountdownPill({
    super.key,
    required this.endsAt,
    required this.color,
    required this.onColor,
  });

  final DateTime endsAt;
  final Color color;
  final Color onColor;

  @override
  State<GiftCountdownPill> createState() => _GiftCountdownPillState();
}

class _GiftCountdownPillState extends State<GiftCountdownPill> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = formatCountdown(widget.endsAt.difference(DateTime.now()));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 14.r, color: widget.onColor),
            4.horizontalSpace,
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'home_gift_left'.tr(args: [left]),
                  maxLines: 1,
                  style: AppText.semibold14.copyWith(
                    color: widget.onColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
