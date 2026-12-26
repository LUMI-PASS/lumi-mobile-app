import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/detail/detail_card.dart';
import 'package:lumi_pass/common/widget/detail/socials_card.dart';
import 'package:lumi_pass/data/api_model/socials/centre_socials.dart';
import 'package:url_launcher/url_launcher.dart';

/// How to reach the PARTNER — its phone numbers, then its accounts — as a
/// detail card, shared by the activity and the branch page.
///
/// It stands where Lumi's own support used to (business decision, 2026-12-26):
/// a question about a class is the centre's to answer. Lumi support stays on
/// the booking page and in the profile, where the problem is ours.
///
/// A catalogue centre gets `CentreSocialsCard` instead, which explains why
/// there is nothing to book.
class CentreContactCard extends StatelessWidget {
  const CentreContactCard({
    super.key,
    required this.c,
    this.phones = const <String>[],
    this.socials = CentreSocials.empty,
    this.onCall,
    this.onOpen,
  });

  final AppColorScheme c;
  final List<String> phones;
  final CentreSocials socials;

  /// Called as a row is tapped, before it opens — what the centre's statistics
  /// count the tap by. Null counts nothing.
  final VoidCallback? onCall;
  final void Function(SocialLink link)? onOpen;

  /// Whether there is anything to show — callers use it to drop the gap they
  /// put above the card along with it.
  static bool hasAny(List<String> phones, CentreSocials socials) =>
      phones.isNotEmpty || socials.openable.isNotEmpty;

  /// `tel:` wants the number unpunctuated; the row prints it as typed.
  Future<void> _call(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return;
    onCall?.call();
    await launchUrl(Uri.parse('tel:$digits'));
  }

  @override
  Widget build(BuildContext context) {
    if (!hasAny(phones, socials)) return const SizedBox.shrink();
    final rows = <Widget>[
      for (final phone in phones)
        _PhoneRow(c: c, phone: phone, onTap: () => _call(phone)),
      for (final link in socials.openable)
        SocialLinkRow(c: c, link: link, onOpen: onOpen),
    ];

    return DetailCard(
      c: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailCardHeader(
            c: c,
            icon: Assets.icons.detail.iconsaxHeadphone,
            iconGradient: AppGradients.brand,
            title: 'detail_venue_contact'.tr(),
          ),
          14.verticalSpace,
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) 8.verticalSpace,
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// One of the centre's own phone numbers — the same pill its accounts use.
class _PhoneRow extends StatelessWidget {
  const _PhoneRow({
    required this.c,
    required this.phone,
    required this.onTap,
  });

  final AppColorScheme c;
  final String phone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: c.control,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(Icons.call_rounded, size: 18.w, color: AppColors.brandPurple),
            10.horizontalSpace,
            Expanded(
              child: Text(
                phone,
                style: AppText.medium14.copyWith(color: c.textPrimary),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.w,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
