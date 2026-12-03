import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/sizedbox_extensions.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';

/// One row of a settings list: a circular glyph, a label (with an optional
/// muted second line), and a chevron.
///
/// Lives here rather than in `profile_page.dart` because Profile is no longer
/// the only screen made of these rows — Documents is a list of them too, and a
/// second copy of the pill would be a second place to fix.
class SettingsMenuRow extends StatelessWidget {
  const SettingsMenuRow({
    super.key,
    this.icon,
    this.iconAsset,
    required this.label,
    this.trailingValue,
    this.subtitle,
    this.trailing,
    this.danger = false,
    this.onTap,
  }) : assert(icon != null || iconAsset != null);

  /// Material fallback glyph (used by rows without a Figma asset, e.g. theme).
  final IconData? icon;

  /// Iconsax SVG asset. Tinted with the primary ink, or red when [danger].
  final SvgGenImage? iconAsset;
  final String label;
  final String? trailingValue;

  /// Muted second line under the label — the row's current state ("UZ",
  /// "Ko'zlaringiz uchun qulay"). Absent on a row that has none, which then
  /// renders exactly as it always did.
  final String? subtitle;
  final Widget? trailing;
  final bool danger;
  final VoidCallback? onTap;

  /// Renders the row glyph in [ink]: a Material icon or an Iconsax SVG.
  ///
  /// Neutral, not brand-coloured. Every row on this screen used to carry the
  /// brand gradient, which made a list of settings read as one purple block
  /// and left nothing for the colour to point at. It now marks only what the
  /// screen wants pressed — the share button, the switch — and red still
  /// marks the one destructive row.
  Widget _rowIcon(Color ink) {
    if (iconAsset == null) {
      return Icon(icon, size: 20.sp, color: ink);
    }
    return iconAsset!.svg(
      width: 20.sp,
      height: 20.sp,
      colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = danger ? AppColors.error : c.textPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(40.r),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: danger
                    ? AppColors.error.withValues(alpha: 0.12)
                    : c.control,
              ),
              child: _rowIcon(ink),
            ),
            12.kw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.semibold14.copyWith(
                      color: danger ? AppColors.error : c.textPrimary,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    2.kh,
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.regular12.copyWith(color: c.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else ...[
              if (trailingValue != null) ...[
                Text(
                  trailingValue!,
                  style: AppText.regular14.copyWith(color: c.textSecondary),
                ),
                6.kw,
              ],
              Icon(Icons.chevron_right_rounded,
                  size: 20.sp, color: c.textSecondary),
              8.kw,
            ],
          ],
        ),
      ),
    );
  }
}
