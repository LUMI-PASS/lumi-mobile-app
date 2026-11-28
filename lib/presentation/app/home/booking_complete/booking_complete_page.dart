import 'package:auto_route/auto_route.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/date_extensions.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/common/widget/auth/gradient_button.dart';
import 'package:lumi_pass/common/widget/cashback_badge.dart';
import 'package:lumi_pass/common/widget/coin_amount.dart';
import 'package:lumi_pass/common/widget/frosted_card.dart';
import 'package:lumi_pass/data/api_model/order/order_model.dart';
import 'package:lumi_pass/data/service/store_review_service.dart';

/// Outcome rendered by [BookingCompletePage] — matches the three Figma
/// "Детали брони" result frames (success / pending / failed).
enum BookingResultStatus { paid, pending, failed }

/// One row of the order-details breakdown card. [value] is pre-formatted
/// (price or date). [negative] paints it red (discounts). [iconAsset] is an
/// optional leading detail-dir SVG.
class OrderLine {
  const OrderLine({
    required this.label,
    required this.value,
    this.iconAsset,
    this.negative = false,
  });

  final String label;
  final String value;
  final SvgGenImage? iconAsset;
  final bool negative;
}

/// Order-status screen (Figma `Детали брони`, node 131:3581). Renders the
/// success, pending or failed variant plus the frosted order-details card when
/// [result] is given.
@RoutePage()
class BookingCompletePage extends StatefulWidget {
  const BookingCompletePage({
    super.key,
    this.status = BookingResultStatus.paid,
    this.result,
    this.lines = const [],
    this.cashbackEarned = 0,
    this.walletApplied = 0,
    this.canReturnToActivity = false,
  });

  final BookingResultStatus status;

  /// Checkout result — supplies the grand total. When null the order-details
  /// card is hidden (e.g. legacy no-arg pushes).
  final CheckoutResult? result;

  /// Breakdown rows (date, per-tier tickets, discounts) shown above the total.
  final List<OrderLine> lines;

  /// Cashback this order earns, in soum. 0 hides the line.
  ///
  /// The estimate the booking sheet showed, carried through rather than read
  /// back: the wallet is credited by the payment webhook, which can land after
  /// this screen does. Re-reading the balance here would show the credit
  /// missing as often as not, so the copy stays deliberately soft ("~").
  final num cashbackEarned;

  /// Wallet balance that settled part of this order, in soum. 0 hides the line.
  ///
  /// The server's figure, carried through. The order card's grand total is
  /// still what the order COST — this says how much of it came off the balance
  /// rather than the card.
  final num walletApplied;

  /// Whether the activity this was bought from is still underneath in the
  /// navigator, so "back to activity" can simply pop to it.
  ///
  /// Only the caller knows: the booking sheet closes itself before pushing
  /// this page, leaving the activity on top, while the external-gateway path
  /// arrives by `pushReplacement` onto a stack of its own. Wrong here and the
  /// primary CTA would pop to a checkout page the parent already left.
  final bool canReturnToActivity;

  @override
  State<BookingCompletePage> createState() => _BookingCompletePageState();
}

class _BookingCompletePageState extends State<BookingCompletePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    // Leaving a PAID result — by either button or a back swipe — is a good
    // moment to ask for a store rating: the ticket is theirs and checkout is
    // behind them. Asked on the way out, never over the success screen itself.
    if (widget.status == BookingResultStatus.paid) {
      StoreReviewService.instance.maybeAsk(trigger: 'booking_paid');
    }
    _ctrl.dispose();
    super.dispose();
  }

  void _goHome() {
    final tabs = context.router.root.innerRouterOf<TabsRouter>(MainRoute.name);
    tabs?.setActiveIndex(0);
    context.router.popUntil((r) => r.settings.name == MainRoute.name);
  }

  /// Per-outcome illustration, copy and the tint of the ambient corner glow
  /// (Figma `Ellipse 1260`).
  ///
  /// [mascot] promotes the outcome to a branded celebration: the mascot becomes
  /// the hero and [image] shrinks to a badge on its corner. Only the happy path
  /// gets one — a cheerful character over "payment failed" reads as mockery, so
  /// those states keep the plain status glyph.
  ({
    AssetGenImage image,
    AssetGenImage? mascot,
    Color glow,
    String title,
    String desc
  }) get _variant {
    switch (widget.status) {
      case BookingResultStatus.paid:
        return (
          image: Assets.images.paymentSuccess,
          mascot: Assets.images.mascot.mascotHello,
          glow: AppColors.green,
          title: 'order_paid_title'.tr(),
          desc: 'order_paid_desc'.tr(),
        );
      case BookingResultStatus.pending:
        return (
          image: Assets.images.paymentLoading,
          mascot: null,
          glow: AppColors.warning,
          title: 'order_pending_title'.tr(),
          desc: 'order_pending_desc'.tr(),
        );
      case BookingResultStatus.failed:
        return (
          image: Assets.images.paymentWarning,
          mascot: null,
          glow: AppColors.error,
          title: 'order_failed_title'.tr(),
          desc: 'order_failed_desc'.tr(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = _variant;
    final showCard = widget.result != null &&
        (widget.lines.isNotEmpty || (widget.result?.totalAmount ?? 0) > 0);

    return AnnotatedRegion(
      value: c.overlayStyle,
      child: Scaffold(
        backgroundColor: c.canvas,
        body: Stack(
          children: [
            _glow(v.glow),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      'order_details'.tr(),
                      style: AppText.medium16.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          // IntrinsicHeight gives the Column a bounded height
                          // (max of its content and the viewport). Without it the
                          // SingleChildScrollView hands down an unbounded height
                          // and the Spacer/Expanded children below throw
                          // "RenderFlex … unbounded height", which cascades into a
                          // "RenderBox was not laid out" crash on this page.
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                const Spacer(flex: 2),
                                _outcome(c, v),
                                const Spacer(flex: 2),
                                if (showCard)
                                  _OrderCard(
                                    result: widget.result!,
                                    lines: widget.lines,
                                    // Only on a paid order: a pending or failed
                                    // payment has earned nothing yet, and
                                    // promising a credit there would be a lie
                                    // the buyer reads before the refund.
                                    cashbackEarned:
                                        widget.status == BookingResultStatus.paid
                                            ? widget.cashbackEarned
                                            : 0,
                                    walletApplied: widget.walletApplied,
                                  ),
                                16.verticalSpace,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _bottomBar(c),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mascot hero with the status glyph pinned to its lower-right, ringed in the
  /// page background so it reads as a badge rather than a sticker. The glyph is
  /// what actually says "paid" — the mascot only carries the brand — so it
  /// stays present at a legible size instead of being dropped.
  Widget _celebration(AppColorScheme c, AssetGenImage mascot, AssetGenImage glyph) {
    return SizedBox(
      width: 132.w,
      height: 132.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          mascot.image(
            width: 132.w,
            height: 132.w,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          Positioned(
            right: 0,
            bottom: 4.h,
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: c.scaffoldBg,
                shape: BoxShape.circle,
              ),
              child: glyph.image(width: 36.w, height: 36.w),
            ),
          ),
        ],
      ),
    );
  }

  /// Soft corner halo tinted by the outcome — Figma's blurred `Ellipse 1260`.
  Widget _glow(Color color) => Positioned(
        left: -40.w,
        top: -40.h,
        child: IgnorePointer(
          child: Container(
            width: 240.w,
            height: 240.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.28),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      );

  /// Status illustration + title + description, animated in on first frame.
  Widget _outcome(
    AppColorScheme c,
    ({
      AssetGenImage image,
      AssetGenImage? mascot,
      Color glow,
      String title,
      String desc
    }) v,
  ) =>
      Column(
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 0.6, end: 1.0).animate(
              CurvedAnimation(
                parent: _ctrl,
                curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
              ),
            ),
            child: v.mascot == null
                ? v.image.image(width: 48.w, height: 48.w)
                : _celebration(c, v.mascot!, v.image),
          ),
          12.verticalSpace,
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _ctrl,
              curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
            ),
            child: Column(
              children: [
                Text(
                  v.title,
                  textAlign: TextAlign.center,
                  style: AppText.heading20.copyWith(color: c.textPrimary),
                ),
                4.verticalSpace,
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Text(
                    v.desc,
                    textAlign: TextAlign.center,
                    style: AppText.regular14.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  /// Back to the page they bought from, keeping the whole stack — the ticket
  /// is theirs now, and what they usually want next is the venue: how to get
  /// there and who to call about the booking.
  void _backToActivity() => Navigator.of(context).maybePop();

  /// The CTA bar pinned above the home indicator on an opaque bar.
  ///
  /// When the activity is still underneath ([BookingCompletePage.canReturnToActivity])
  /// it becomes the primary action and "Главный" drops to a quiet second line:
  /// dumping a parent on the home tab loses the thing they just paid for, and
  /// the centre's phone numbers — which only unlock once an order is paid —
  /// live on the page this pops back to.
  Widget _bottomBar(AppColorScheme c) => Container(
        width: double.infinity,
        color: c.scaffoldBg,
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        child: SafeArea(
          top: false,
          child: widget.canReturnToActivity
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GradientButton(
                      text: 'order_back_to_activity'.tr(),
                      onPressed: _backToActivity,
                    ),
                    4.verticalSpace,
                    TextButton(
                      onPressed: _goHome,
                      child: Text(
                        'nav_main'.tr(),
                        style:
                            AppText.medium14.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                )
              : GradientButton(text: 'nav_main'.tr(), onPressed: _goHome),
        ),
      );
}

/// "Детали брони" breakdown card: the same frosted summary the booking sheet
/// shows before payment — per-tier tickets, date, discounts and the grand total.
class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.result,
    required this.lines,
    this.cashbackEarned = 0,
    this.walletApplied = 0,
  });

  final CheckoutResult result;
  final List<OrderLine> lines;
  final num cashbackEarned;
  final num walletApplied;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FrostedCard(
      borderWidth: 2,
      borderRadius: BorderRadius.circular(12.r),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  gradient: AppGradients.indigo,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Assets.icons.detail.iconsaxReceipt.svg(
                  width: 14.w,
                  height: 14.w,
                  colorFilter: const ColorFilter.mode(
                      AppColors.onBrand, BlendMode.srcIn),
                ),
              ),
              6.horizontalSpace,
              Text('order_details'.tr(),
                  style:
                      AppText.semibold16.copyWith(color: colors.textPrimary)),
            ],
          ),
          for (final l in lines) ...[
            16.verticalSpace,
            Row(
              children: [
                if (l.iconAsset != null) ...[
                  l.iconAsset!.svg(
                    width: 20.w,
                    height: 20.w,
                    colorFilter:
                        ColorFilter.mode(colors.textSecondary, BlendMode.srcIn),
                  ),
                  8.horizontalSpace,
                ],
                Expanded(
                  child: Text(l.label,
                      style: AppText.regular14
                          .copyWith(color: colors.textSecondary)),
                ),
                Text(
                  l.value,
                  style: AppText.semibold14.copyWith(
                    color: l.negative ? AppColors.error : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
          16.verticalSpace,
          // Paid with Lumi Coin: no so'm was charged, so the so'm total would
          // be quoting a payment that never happened. The line says what was
          // actually spent instead.
          if (result.paidWithNewCoins)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'new_coins_paid_with'
                      .tr(args: [result.newCoinAmount.toGrouped()]),
                  style: AppText.bold18.copyWith(color: colors.textPrimary),
                ),
                // What is left to spend, straight from the server's answer.
                // Absent on a backend that did not say, and then left out
                // rather than guessed.
                if (result.newCoinBalance != null) ...[
                  8.verticalSpace,
                  Text(
                    'new_coins_balance_line'
                        .tr(args: [result.newCoinBalance!.toGrouped()]),
                    style: AppText.regular14
                        .copyWith(color: colors.textSecondary),
                  ),
                ],
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: Text('book_grand_total'.tr(),
                      style: AppText.bold18
                          .copyWith(color: colors.textSecondary)),
                ),
                Text(result.totalAmount.toRawUzsPrice(),
                    style: AppText.bold18.copyWith(color: colors.textPrimary)),
              ],
            ),
          // How the total was settled, when part of it came off the balance.
          if (walletApplied > 0) ...[
            12.verticalSpace,
            Row(
              children: [
                Expanded(
                  child: Text('wallet_paid_from_balance'.tr(),
                      style: AppText.regular14
                          .copyWith(color: colors.textSecondary)),
                ),
                CoinAmount(
                  amount: walletApplied,
                  prefix: '−',
                  style: AppText.semibold14,
                  color: AppColors.green,
                ),
              ],
            ),
          ],
          if (cashbackEarned > 0) ...[
            12.verticalSpace,
            CashbackCreditedLine(amount: cashbackEarned),
          ],
        ],
      ),
    );
  }
}
