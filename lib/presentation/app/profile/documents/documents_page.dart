import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/sizedbox_extensions.dart';
import 'package:lumi_pass/common/extensions/theme_extensions.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/base_app_bar.dart';
import 'package:lumi_pass/common/widget/settings_menu_row.dart';
import 'package:url_launcher/url_launcher.dart';

/// The legal documents the app has to make reachable: the public offer every
/// sign-in agrees to, and the privacy policy the stores require a link to.
///
/// Both are published on lumipass.uz, so the rows open the browser rather than
/// shipping a second copy of the text in the bundle — one that would go stale
/// the first time the lawyers change a clause.
@RoutePage()
class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  /// Same URL the sign-in consent line links to
  /// (`AuthAgreementText`) — the offer is one document, not two.
  static const publicOfferUrl = 'https://lumipass.uz/public-offer';
  static const privacyPolicyUrl = 'https://lumipass.uz/privacy-policy';

  /// Opens [url] outside the app. On the failure the plugin reports — no
  /// browser, or a URL the platform refuses — the row says so instead of
  /// looking like a dead tap.
  Future<void> _open(BuildContext context, String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('document_open_failed'.tr())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.canvas,
      appBar: BaseAppBar(title: 'documents_title'.tr()),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          children: [
            SettingsMenuRow(
              icon: Icons.description_outlined,
              label: 'document_public_offer'.tr(),
              subtitle: 'document_open_hint'.tr(),
              onTap: () => _open(context, publicOfferUrl),
            ),
            8.kh,
            SettingsMenuRow(
              icon: Icons.privacy_tip_outlined,
              label: 'document_privacy_policy'.tr(),
              subtitle: 'document_open_hint'.tr(),
              onTap: () => _open(context, privacyPolicyUrl),
            ),
            16.kh,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                'documents_subtitle'.tr(),
                style: AppText.regular12
                    .copyWith(color: context.colors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
