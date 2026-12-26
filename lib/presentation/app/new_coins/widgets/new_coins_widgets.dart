import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/date_extensions.dart';
import 'package:lumi_pass/common/extensions/sizedbox_extensions.dart';
import 'package:lumi_pass/common/extensions/theme_extensions.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/coin_amount.dart';
import 'package:lumi_pass/common/widget/frosted_card.dart';
import 'package:lumi_pass/common/widget/gift_countdown_text.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';

/// The balance, and the clock on it.
///
/// A brand-gradient hero: the one number that can be spent, large, then the
/// deadline that matters most — the soonest one. The lots behind that number
/// are listed underneath only when there is more than one, because a single
/// lot says nothing the hero has not already said.
class NewCoinsBalanceCard extends StatelessWidget {
  const NewCoinsBalanceCard({super.key, required this.balance});

  final NewCoinBalance balance;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final expiry = balance.nearestExpiry;
    final onHero = c.onPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: AppGradients.brand,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'new_coins_balance_label'.tr(),
                style: AppText.medium14
                    .copyWith(color: onHero.withValues(alpha: 0.85)),
              ),
              10.kh,
              CoinAmount(
                amount: balance.balance,
                style: AppText.phone32,
                color: onHero,
              ),
              if (expiry != null && balance.nearestExpiryCoins > 0) ...[
                14.kh,
                _HeroChip(
                  leading: Icons.schedule_rounded,
                  // The figure above already says how many: the count is
                  // repeated only when a PART of the balance goes first.
                  label: balance.nearestExpiryCoins >= balance.balance
                      ? 'new_coins_valid_until'
                          .tr(args: [expiry.toRussianShortFormat(context)])
                      : 'new_coins_expire_on'.tr(args: [
                          balance.nearestExpiryCoins.toGrouped(),
                          expiry.toRussianShortFormat(context),
                        ]),
                ),
              ],
            ],
          ),
        ),
        if (balance.lots.length > 1) ...[
          12.kh,
          FrostedCard(
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 14.h),
            borderRadius: BorderRadius.circular(20.r),
            child: Column(
              children: [
                for (final lot in balance.lots) ...[
                  10.kh,
                  _LotRow(lot: lot),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A translucent pill on the gradient hero, carrying the expiry line.
class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.label, required this.leading});

  final String label;
  final IconData leading;

  @override
  Widget build(BuildContext context) {
    final onHero = context.colors.onPrimary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: onHero.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(leading, size: 14.w, color: onHero),
          5.kw,
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.medium12.copyWith(color: onHero),
            ),
          ),
        ],
      ),
    );
  }
}

class _LotRow extends StatelessWidget {
  const _LotRow({required this.lot});

  final NewCoinLot lot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final expiresAt = lot.expiresAt;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lot.kind.labelKey.tr(),
                style: AppText.medium14.copyWith(color: c.textPrimary),
              ),
              2.kh,
              Text(
                // Loose coins carry no deadline, and saying so is the point of
                // buying them.
                expiresAt == null
                    ? 'new_coins_never_expire'.tr()
                    : 'new_coins_valid_until'
                        .tr(args: [expiresAt.toRussianShortFormat(context)]),
                style: AppText.regular12.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        CoinAmount(
          amount: lot.coinsLeft,
          style: AppText.semibold14,
          color: c.textPrimary,
        ),
      ],
    );
  }
}

/// The colours one pack is shown in: a pale tint, the accent and a deep shade.
///
/// Every pack on the shelf gets its own, so swiping between packs repaints the
/// whole screen — the wash behind the coin, the frame of the card and the Buy
/// button all follow the pack in front.
class NewCoinTone {
  const NewCoinTone({
    required this.light,
    required this.accent,
    required this.deep,
    required this.art,
    this.onAccent = AppColors.white,
  });

  final Color light;
  final Color accent;
  final Color deep;

  /// The glass coin rendered in this tone — the artwork at the top of the
  /// pack's page.
  final AssetGenImage art;

  /// Ink for a label sitting on [button].
  final Color onAccent;

  static final _orange = NewCoinTone(
    art: Assets.icons.coinLumiGlassOrange,
    light: AppColors.coinOrangeLight,
    accent: AppColors.coinOrange,
    deep: AppColors.coinOrangeDeep,
  );
  static final _violet = NewCoinTone(
    art: Assets.icons.coinLumiGlassViolet,
    light: AppColors.coinVioletLight,
    accent: AppColors.brandPink,
    deep: AppColors.brandPurple,
  );
  static final _blue = NewCoinTone(
    art: Assets.icons.coinLumiGlassBlue,
    light: AppColors.coinBlueLight,
    accent: AppColors.coinBlue,
    deep: AppColors.coinBlueDeep,
  );
  static final _gold = NewCoinTone(
    art: Assets.icons.coinLumiGlass,
    light: AppColors.coinGoldLight,
    accent: AppColors.coinGold,
    deep: AppColors.coinGoldDeep,
    onAccent: AppColors.ink,
  );
  static final _mint = NewCoinTone(
    art: Assets.icons.coinLumiGlassMint,
    light: AppColors.coinMintLight,
    accent: AppColors.coinMint,
    deep: AppColors.coinMintDeep,
    onAccent: AppColors.ink,
  );

  static final _mainTones = [_orange, _violet, _blue, _gold];

  /// The tone of the main pack at [index] on the shelf.
  static NewCoinTone main(int index) => _mainTones[index % _mainTones.length];

  /// Extra packs share one tone — they are one kind of thing, a top-up.
  static final NewCoinTone extra = _mint;

  /// Left→right fill of the Buy button.
  LinearGradient get button => LinearGradient(
        colors: [Color.lerp(accent, light, 0.4)!, accent],
      );

  /// Top→bottom frame around the "what's in the pack" card.
  LinearGradient get frame => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [light, accent],
      );

  static NewCoinTone lerp(NewCoinTone a, NewCoinTone b, double t) =>
      NewCoinTone(
        light: Color.lerp(a.light, b.light, t)!,
        accent: Color.lerp(a.accent, b.accent, t)!,
        deep: Color.lerp(a.deep, b.deep, t)!,
        art: t < 0.5 ? a.art : b.art,
        onAccent: Color.lerp(a.onAccent, b.onAccent, t)!,
      );
}

/// The wash behind the screen: the pack's colour at the top edge, gone by the
/// middle.
///
/// In light it leads with [NewCoinTone.light], the pale tint, and lets the
/// full-strength accent through only as a trace, so the stage's dark ink is
/// readable the whole way down. In dark the pale tint would be a glaring band
/// under white ink, so the wash is the pack's deep shade instead, thinning
/// into the dark stage.
class NewCoinsBackdrop extends StatelessWidget {
  const NewCoinsBackdrop({super.key, required this.tone});

  final NewCoinTone tone;

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.isDark;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.18, 0.38, 0.6],
              colors: isDark
                  ? [
                      tone.deep.withValues(alpha: 0.62),
                      tone.deep.withValues(alpha: 0.38),
                      tone.accent.withValues(alpha: 0.10),
                      tone.accent.withValues(alpha: 0),
                    ]
                  : [
                      tone.light,
                      tone.light.withValues(alpha: 0.78),
                      tone.accent.withValues(alpha: 0.14),
                      tone.accent.withValues(alpha: 0),
                    ],
            ),
          ),
        ),
        // A pale bloom off the top edge, so the colour reads as lit rather
        // than as a flat band. Strong on the light stage, where it has only a
        // pale wash to show against; a hint on the dark one.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.35, -1.05),
              radius: 0.75,
              colors: [
                AppColors.white.withValues(alpha: isDark ? 0.12 : 0.6),
                AppColors.white.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The coin, floating over a glow of the pack's colour.
class NewCoinArt extends StatefulWidget {
  const NewCoinArt({super.key, required this.tone});

  final NewCoinTone tone;

  @override
  State<NewCoinArt> createState() => _NewCoinArtState();
}

class _NewCoinArtState extends State<NewCoinArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = 168.w;
    final coin = 132.w;
    final tone = widget.tone;
    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // The pack's own colour, denser at the centre, gives the coin
              // a ground to sit on: the pale tint on the light stage, a glow
              // of the accent on the dark one.
              gradient: RadialGradient(
                colors: context.colors.isDark
                    ? [
                        tone.accent.withValues(alpha: 0.38),
                        tone.accent.withValues(alpha: 0),
                      ]
                    : [
                        tone.light.withValues(alpha: 0.85),
                        tone.light.withValues(alpha: 0),
                      ],
              ),
            ),
            child: SizedBox(width: box, height: box),
          ),
          AnimatedBuilder(
            animation: _float,
            builder: (_, child) => Transform.translate(
              offset: Offset(
                0,
                -6.h * Curves.easeInOut.transform(_float.value) + 3.h,
              ),
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: tone.accent.withValues(alpha: 0.55),
                    blurRadius: 36.r,
                    offset: Offset(0, 12.h),
                  ),
                ],
              ),
              // The rendered glass coin in the pack's colour, for the hero
              // only. Inline amounts keep the plain `coinLumi`, which stays
              // legible at text size.
              child: tone.art.image(
                width: coin,
                height: coin,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The regular price of a discounted [pack], struck through and followed by a
/// space, to sit in front of the price charged. Empty without a discount, so a
/// line can always start with it. Set smaller than any price it stands beside:
/// the figure to read first is the one that is paid.
TextSpan newCoinOldPriceSpan(NewCoinPack pack, Color color) {
  final old = pack.oldPrice;
  if (old == null) return const TextSpan();
  return TextSpan(
    children: [
      TextSpan(
        text: old.toRawUzsPrice(),
        style: TextStyle(
          color: color,
          fontSize: 13.sp,
          fontWeight: FontWeight.w400,
          decoration: TextDecoration.lineThrough,
          decorationColor: color,
        ),
      ),
      const TextSpan(text: '  '),
    ],
  );
}

/// The top of one pack's page. What the pack gives leads: the coin count is
/// the headline, with how long the coins last beside it. The pack's name and
/// price are labels above and below it — the price is repeated on the Buy bar,
/// so it does not need to compete with the count here.
class NewCoinPackHeader extends StatelessWidget {
  const NewCoinPackHeader({
    super.key,
    required this.pack,
    required this.tone,
    this.isBestOffer = false,
    this.isCurrent = false,
    this.giftCoins = 0,
  });

  final NewCoinPack pack;
  final NewCoinTone tone;
  final bool isBestOffer;

  /// The first-pack gift on top of [pack]'s coins: "+10" beside the count.
  /// 0 while it is not on offer.
  final int giftCoins;

  /// The buyer's live tariff. Its badge takes the place of "best offer":
  /// the two side by side do not fit beside the name.
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textPrimary.withValues(alpha: 0.6);
    return Column(
      children: [
        NewCoinArt(tone: tone),
        8.kh,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                pack.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bold18.copyWith(color: muted),
              ),
            ),
            if (isCurrent) ...[
              8.kw,
              const _CurrentPlanBadge()
            ] else if (isBestOffer) ...[
              8.kw,
              const _BestOfferBadge()
            ],
          ],
        ),
        6.kh,
        // The headline: how many coins this pack puts on the balance.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoinAmount(
                amount: pack.coins,
                style: AppText.phone32.copyWith(
                  fontSize: 44.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
                color: context.colors.textPrimary,
              ),
              if (giftCoins > 0) ...[10.kw, _GiftBadge(coins: giftCoins)],
            ],
          ),
        ),
        8.kh,
        // The regular price, on a line of its own over the one charged while a
        // discount runs.
        if (pack.oldPrice != null)
          Text.rich(
            newCoinOldPriceSpan(pack, muted),
            style: AppText.semibold16.copyWith(color: muted),
            maxLines: 1,
          ),
        // What it costs, and for how long — "159 000 so'm / 30 kun". The price
        // is in full ink, the days are not.
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: pack.price.toRawUzsPrice()),
              if (pack.validDays > 0)
                TextSpan(
                  text:
                      ' / ${'new_coins_days'.tr(args: ['${pack.validDays}'])}',
                  style: TextStyle(color: muted),
                ),
            ],
          ),
          // The colour on the Text, where the stage-contrast test reads it.
          style:
              AppText.semibold16.copyWith(color: context.colors.textPrimary),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// A pill carrying one figure — "40 Lumi Coin", "30 days", "−12%".
///
/// One fill, not two: both of its grounds are the stage's paper — the
/// header's own pill and a feature row's panel — so the chip is a tint of the
/// ink it carries either way.
class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: context.colors.textPrimary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Text(
        label,
        style: AppText.semibold12.copyWith(color: context.colors.textPrimary),
      ),
    );
  }
}

/// One line of what a pack gives: what it is, a sentence about it, and the
/// figure — on a chip — when there is one.
class NewCoinFeature {
  const NewCoinFeature({
    required this.icon,
    required this.title,
    this.body,
    this.chip,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? chip;
}

/// "What's in the pack": a frame in the pack's colour around two paper panels
/// — a heading, then every [NewCoinFeature] as a row.
class NewCoinPackFeatures extends StatelessWidget {
  const NewCoinPackFeatures({
    super.key,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.features,
    this.giftCoins = 0,
    this.giftEndsAt,
  });

  final NewCoinTone tone;
  final String title;
  final String subtitle;
  final List<NewCoinFeature> features;

  /// The first-pack gift, on a panel of its own over everything else: it is
  /// the one thing here that can run out. 0 while it is not on offer.
  final int giftCoins;

  /// When the gift really stops being given. Null when it has no deadline.
  final DateTime? giftEndsAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        gradient: tone.frame,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (giftCoins > 0) ...[
            _GiftPanel(coins: giftCoins, endsAt: giftEndsAt),
            6.kh,
          ],
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: context.colors.coinPanel,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Row(
              children: [
                Assets.icons.coinLumi.image(width: 32.w, height: 32.w),
                12.kw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.semibold16
                            .copyWith(color: context.colors.textPrimary),
                      ),
                      2.kh,
                      Text(
                        subtitle,
                        style: AppText.regular13
                            .copyWith(color: context.colors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          6.kh,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: context.colors.coinPanel,
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Column(
              children: [
                for (var i = 0; i < features.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colors.textPrimary.withValues(alpha: 0.08),
                    ),
                  _FeatureRow(feature: features[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "+10" with a gift, on the gold the Home banner wears.
class _GiftBadge extends StatelessWidget {
  const _GiftBadge({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.coinGold,
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.card_giftcard_rounded, size: 18.w, color: AppColors.ink),
          4.kw,
          Text(
            '+${coins.toGrouped()}',
            style: AppText.bold18.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

/// The first-pack gift at the top of the pack's card: what it is, how to get
/// it, and — only when the server keeps a deadline — the time left.
class _GiftPanel extends StatelessWidget {
  const _GiftPanel({required this.coins, required this.endsAt});

  final int coins;
  final DateTime? endsAt;

  @override
  Widget build(BuildContext context) {
    final endsAt = this.endsAt;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.coinGold,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32.w,
            child: Icon(
              Icons.card_giftcard_rounded,
              size: 28.w,
              color: AppColors.ink,
            ),
          ),
          12.kw,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home_gift_title'.tr(args: [coins.toGrouped()]),
                  style: AppText.semibold16.copyWith(color: AppColors.ink),
                ),
                2.kh,
                Text(
                  endsAt == null
                      ? 'new_coins_feat_bonus_body'.tr()
                      : 'home_gift_subtitle_timed'.tr(),
                  style: AppText.regular13
                      .copyWith(color: AppColors.ink.withValues(alpha: 0.75)),
                ),
                if (endsAt != null) ...[
                  8.kh,
                  GiftCountdownPill(
                    endsAt: endsAt,
                    color: AppColors.ink,
                    onColor: AppColors.coinGold,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final NewCoinFeature feature;

  @override
  Widget build(BuildContext context) {
    final body = feature.body;
    final chip = feature.chip;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        children: [
          Icon(
            feature.icon,
            size: 26.w,
            color: context.colors.textPrimary.withValues(alpha: 0.75),
          ),
          14.kw,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: AppText.semibold16
                      .copyWith(color: context.colors.textPrimary),
                ),
                if (body != null) ...[
                  2.kh,
                  Text(
                    body,
                    style: AppText.regular13
                        .copyWith(color: context.colors.textSecondary),
                  ),
                ],
                if (chip != null) ...[
                  8.kh,
                  _ValueChip(label: chip),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The one action on the screen, pinned to the bottom in the colour of the
/// pack in front: Buy, with the price on a chip beside it. The page scrolls
/// away underneath, behind a fade to the page colour.
class NewCoinsBuyBar extends StatelessWidget {
  const NewCoinsBuyBar({
    super.key,
    required this.tone,
    required this.isLoading,
    required this.onBuy,
    this.price,
    this.dots,
    this.label,
    this.isCurrent = false,
    this.onChangePlan,
    this.onHelp,
  });

  final NewCoinTone tone;

  /// "How do coins work?" — a quiet text link over the button that opens the
  /// coin FAQ screen. Not a second button: Buy stays
  /// the one action. Null hides it (the checkout page has no FAQ).
  final VoidCallback? onHelp;

  /// The button's word. Null is "Buy".
  final String? label;

  /// The pack in front is the buyer's live tariff. With [onChangePlan] the
  /// button offers to change it; without, it says so, is dimmed, and does
  /// nothing.
  final bool isCurrent;

  /// What "change subscription" does on the live tariff — the shelf brings
  /// another pack forward, where the real change-of-tariff button is.
  final VoidCallback? onChangePlan;

  /// Shown on a chip beside the label. Null leaves the label alone — the
  /// checkout page states the sum just above the bar and need not repeat it.
  final num? price;
  final bool isLoading;
  final VoidCallback? onBuy;

  /// The carousel's page dots, shown over the button. Null with a lone pack.
  final Widget? dots;

  @override
  Widget build(BuildContext context) {
    final dots = this.dots;
    final price = this.price;
    final stage = context.colors.coinStage;
    final bar = Container(
      color: stage,
      padding: EdgeInsets.fromLTRB(
        16.w,
        0,
        16.w,
        // `padding`, not `viewPadding`: on the Тарифы tab the tabs scaffold
        // runs `extendBody: true`, so Flutter reports the nav pill's height
        // here and Buy clears it. Pushed full-screen there is no pill and
        // this is the safe-area inset, exactly as before.
        16.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dots != null) ...[dots, 14.kh],
          if (onHelp != null) ...[
            // A pill, dressed like the balance pill over the shelf: paper on
            // the wash with a hairline of ink, so the words hold against any
            // pack's colour in either theme.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onHelp,
              child: Container(
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 8.w, 8.h),
                decoration: BoxDecoration(
                  color: context.colors.coinPanel.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(40.r),
                  border: Border.all(
                    color: context.colors.textPrimary.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.help_outline_rounded,
                      size: 18.w,
                      color: tone.accent,
                    ),
                    6.kw,
                    Text(
                      'new_coins_faq_link'.tr(),
                      style: AppText.semibold14
                          .copyWith(color: context.colors.textPrimary),
                    ),
                    2.kw,
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18.w,
                      color: context.colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            12.kh,
          ],
          GestureDetector(
            onTap: isLoading
                ? null
                : isCurrent
                    ? onChangePlan
                    : onBuy,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: isCurrent && onChangePlan == null ? 0.55 : 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 58.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: tone.button,
                  borderRadius: BorderRadius.circular(18.r),
                  boxShadow: [
                    BoxShadow(
                      color: tone.accent.withValues(alpha: 0.5),
                      blurRadius: 24.r,
                      offset: Offset(0, 8.h),
                    ),
                  ],
                ),
                child: isLoading
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(tone.onAccent),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isCurrent
                                ? (onChangePlan != null
                                    ? 'new_coins_change_subscription'.tr()
                                    : 'new_coins_current_plan'.tr())
                                : label ?? 'new_coins_buy_btn'.tr(),
                            style: AppText.semibold16
                                .copyWith(color: tone.onAccent),
                          ),
                          if (price != null && !isCurrent) ...[
                            10.kw,
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 9.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: tone.onAccent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                price.toRawUzsPrice(),
                                style: AppText.semibold14
                                    .copyWith(color: tone.onAccent),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The page fades out in this strip, and is gone before the dots: they
        // and everything under them sit on solid ground, never on a row's text.
        IgnorePointer(
          child: Container(
            height: 36.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [stage.withValues(alpha: 0), stage],
              ),
            ),
          ),
        ),
        bar,
      ],
    );
  }
}

/// "Current plan" — on the pack the buyer holds now, in that pack's colour.
/// "Current" — on the buyer's live tariff. Dressed exactly like
/// [_BestOfferBadge], whose place it takes: the pack's own tone washed into
/// the card behind it, so a badge in that tone all but disappeared.
class _CurrentPlanBadge extends StatelessWidget {
  const _CurrentPlanBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(6.w, 2.h, 9.w, 2.h),
      decoration: BoxDecoration(
        gradient: AppGradients.indigo,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 12.w, color: AppColors.white),
          4.kw,
          Text(
            'new_coins_current_badge'.tr(),
            // Line box trimmed to the glyphs, split evenly above and below,
            // so the word centres on the icon beside it instead of riding
            // low under the font's default leading.
            style: AppText.bold10.copyWith(
              color: AppColors.white,
              height: 1.0,
              leadingDistribution: TextLeadingDistribution.even,
            ),
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
        ],
      ),
    );
  }
}

/// "BEST OFFER" — the badge on the pack whose coin is cheapest.
class _BestOfferBadge extends StatelessWidget {
  const _BestOfferBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(6.w, 2.h, 9.w, 2.h),
      decoration: BoxDecoration(
        gradient: AppGradients.indigo,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Assets.icons.coupons.icLightning.svg(width: 12.w, height: 12.w),
          4.kw,
          Text(
            'coupon_best_offer'.tr(),
            // Line box trimmed to the glyphs, split evenly above and below,
            // so the word centres on the icon beside it instead of riding
            // low under the font's default leading.
            style: AppText.bold10.copyWith(
              color: AppColors.white,
              height: 1.0,
              leadingDistribution: TextLeadingDistribution.even,
            ),
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
        ],
      ),
    );
  }
}

/// Which card of the carousel is in front.
class NewCoinsDots extends StatelessWidget {
  const NewCoinsDots({super.key, required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 8.w,
          height: 8.w,
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          decoration: BoxDecoration(
            color: i == active ? c.textPrimary : c.border,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

/// The buy action on a pack card — the brand pill `AksiyaBottomBar` uses, at
/// card width.
class NewCoinsBuyButton extends StatelessWidget {
  const NewCoinsBuyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final live = enabled && !isLoading;
    return GestureDetector(
      onTap: live ? onTap : null,
      child: Container(
        height: 46.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: enabled ? AppGradients.brand : null,
          color: enabled ? null : c.disabled,
          borderRadius: BorderRadius.circular(44.r),
        ),
        child: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(c.onPrimary),
                ),
              )
            : Text(
                label,
                style: AppText.medium16.copyWith(color: c.onPrimary),
              ),
      ),
    );
  }
}
