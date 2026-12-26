import 'package:auto_route/auto_route.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/base/base_page.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/auth/auth_agreement_text.dart';
import 'package:lumi_pass/common/widget/auth/auth_scaffold.dart';
import 'package:lumi_pass/common/widget/bouncing_button.dart';
import 'package:lumi_pass/presentation/auth/interests/parent_interests_page.dart';
import 'package:lumi_pass/presentation/auth/login/bloc/login_cubit.dart';
import 'package:lumi_pass/presentation/auth/login/bloc/login_state.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_login_button.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_login_sheet.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';

/// Sign-in and sign-up in one — Telegram first, with SMS as the small option under it
/// (see `PhoneLoginPage`).
@RoutePage()
class LoginPage extends BasePage<LoginCubit, LoginBuildable, LoginListenable> {
  const LoginPage({super.key});

  @override
  void listener(BuildContext context, LoginListenable state) {
    switch (state.effect) {
      case LoginEffect.telegram:
        _showTelegram(context, state.telegramLogin!);
      case LoginEffect.signedIn:
        enterAppAfterSignIn(context);
      case LoginEffect.verify:
      case LoginEffect.reg:
        break;
    }
    super.listener(context, state);
  }

  Future<void> _showTelegram(
    BuildContext context,
    TelegramWebLogin login,
  ) async {
    final cubit = context.read<LoginCubit>();
    final callback = await TelegramLoginSheet.show(context, login);
    // Null: the sheet was closed, the login is abandoned.
    if (callback != null) await cubit.finishTelegramLogin(login, callback);
  }

  @override
  Widget builder(BuildContext context, LoginBuildable state) {
    final colors = context.colors;

    return AuthScaffold(
      child: Column(
        children: [
          Expanded(
            child: Center(
              // Scrolls only where a small screen or a large font needs it.
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    Assets.images.mascot.mascotHelloClean.image(
                      height: 200.h,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'auth_title'.tr(),
                      textAlign: TextAlign.center,
                      style:
                          AppText.title24.copyWith(color: colors.textPrimary),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'auth_welcome_subtitle'.tr(),
                      textAlign: TextAlign.center,
                      style: AppText.regular14
                          .copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The one primary action: it needs no phone number and does
                // not depend on an SMS arriving.
                TelegramLoginButton(
                  loading: state.telegramLoading,
                  onPressed: () =>
                      context.read<LoginCubit>().startTelegramLogin(),
                ),
                SizedBox(height: 4.h),
                _SmsOption(
                  onTap: () {
                    // A Telegram login is opening or finishing: let it.
                    if (state.telegramLoading) return;
                    context.router.push(PhoneLoginRoute());
                  },
                ),
                SizedBox(height: 8.h),
                AuthAgreementText(
                  prefix: 'oferta_agree_prefix'.tr(),
                  linkText: 'oferta_link_text'.tr(),
                  suffix: 'oferta_agree_suffix'.tr(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "SMS kod orqali davom etish ›" — the quiet alternative under the
/// Telegram button, styled like the one on Telegram's own login page.
class _SmsOption extends StatelessWidget {
  const _SmsOption({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Bouncing(
      onTap: onTap,
      child: Container(
        height: 44.h,
        alignment: Alignment.center,
        color: Colors.transparent,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'sms_login_option'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.medium14.copyWith(
                  color: AppColors.telegramBlue,
                  // By default the extra line height goes mostly above the
                  // letters, which leaves them below the arrow's centre.
                  leadingDistribution: TextLeadingDistribution.even,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            // Now centred on the capitals; one down is the middle of a mostly
            // lowercase line.
            Transform.translate(
              offset: Offset(0, 1.h),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12.r,
                color: AppColors.telegramBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
