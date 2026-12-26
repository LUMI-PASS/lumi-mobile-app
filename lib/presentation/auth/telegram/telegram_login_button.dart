import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/bouncing_button.dart';

/// "Telegram orqali kirish" — the login screen's one primary action, in
/// Telegram's own blue so it is recognised at a glance.
class TelegramLoginButton extends StatelessWidget {
  const TelegramLoginButton({
    super.key,
    required this.onPressed,
    this.loading = false,
  });

  final VoidCallback onPressed;

  /// Before Telegram's page opens, and while the server finishes the login.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Bouncing(
      onTap: () {
        if (!loading) onPressed();
      },
      child: Container(
        height: 50.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.telegramBlue,
          borderRadius: BorderRadius.circular(44.r),
        ),
        child: loading
            ? SizedBox(
                width: 22.r,
                height: 22.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.onBrand),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Assets.icons.telegram.svg(
                    width: 20.r,
                    height: 20.r,
                    colorFilter: const ColorFilter.mode(
                      AppColors.onBrand,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'telegram_login_button'.tr(),
                    style: AppText.medium16.copyWith(color: AppColors.onBrand),
                  ),
                ],
              ),
      ),
    );
  }
}
