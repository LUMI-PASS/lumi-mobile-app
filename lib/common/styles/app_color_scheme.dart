import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';

class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.scaffoldBg,
    required this.canvas,
    required this.pageBg,
    required this.surface,
    required this.coinBand,
    required this.snowFlake,
    required this.coinStage,
    required this.coinPanel,
    required this.trialBand,
    required this.discountBand,
    required this.bottomBar,
    required this.progressTrack,
    required this.control,
    required this.controlBorder,
    required this.segmentTrack,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSection,
    required this.textPlaceholder,
    required this.textMuted,
    required this.border,
    required this.divider,
    required this.disabled,
    required this.error,
    required this.success,
    required this.badgeBorder,
    required this.link,
    required this.auroraBase,
    required this.auroraOrchid,
    required this.auroraBlush,
    required this.auroraLilac,
    required this.auroraMauve,
  });

  /// Which table this is. Drives [isDark] and [overlayStyle].
  final Brightness brightness;

  // ── Brand ─────────────────────────────────────────────────────────────────
  /// Primary actions, active states, selected chips.
  final Color primary;

  /// Content on top of [primary].
  final Color onPrimary;

  // ── Surfaces ──────────────────────────────────────────────────────────────
  /// Scaffold background.
  final Color scaffoldBg;

  /// Tinted backdrop for screens built out of frosted cards (booking), where
  /// [scaffoldBg] would leave the pale cards with no contrast.
  final Color canvas;

  /// Backdrop for card-on-canvas screens (coupons). Tinted like [canvas] in
  /// light; the deepest ink in dark, so a raised [surface] card reads against
  /// it — [canvas]'s dark value sits too close to [surface] to separate.
  final Color pageBg;

  /// Cards, list items, sheets, unselected chips.
  final Color surface;

  /// Fill of the Lumi Coin section's container on the home feed — the block
  /// of colour that says the row is what a coin pack buys. The brand violet
  /// in both themes, pale in light and deep in dark: see
  /// [AppColors.lightCoinBand].
  final Color coinBand;

  /// New Year snow (see `SnowfallOverlay`): a pale lilac in light, where white
  /// flakes would vanish on the near-white page, plain white in dark.
  final Color snowFlake;

  /// Page colour of the Lumi Coin screens — the shelf, its checkout and the
  /// "coins are yours" page. The pack's own colour washes off the top edge
  /// onto it, so it is a near-white in light and the deepest ink in dark.
  final Color coinStage;

  /// The paper panels on [coinStage]: the "what's in the pack" card, the
  /// receipt, the payment tiles, and — translucent — the pills on the wash.
  final Color coinPanel;

  /// Fill of the home feed's "trial lessons" band — one of the coloured
  /// shelves that break up the "Near you" list. A cool tone, so it cannot be
  /// taken for [coinBand] a few rows above it.
  final Color trialBand;

  /// Fill of the home feed's "discounts" band. Warm pink — the discount tag's
  /// own family — and distinct from both [coinBand] and [trialBand].
  final Color discountBand;

  /// Sticky bottom action bars — one step above [surface] in dark so the bar
  /// lifts off the page.
  final Color bottomBar;

  /// Unfilled part of a progress bar sitting on a card.
  final Color progressTrack;

  /// Header icon buttons / avatar tiles.
  final Color control;

  /// Hairline around a [control].
  final Color controlBorder;

  /// The track of a [SegmentedTabSwitch] — what the unpicked halves sit on.
  /// Not [control]: in light mode that is a shade off the canvas and the
  /// track disappeared into the page, so light uses the white card surface;
  /// dark keeps the control grey, since its surface is the canvas again.
  final Color segmentTrack;

  // ── Text ──────────────────────────────────────────────────────────────────
  /// Headings and body copy. Absorbs the old `black`, `label`, `display` and
  /// `primary01`, which were four barely-distinguishable dark inks.
  final Color textPrimary;

  /// Subtitles and captions. Absorbs the old `title`.
  final Color textSecondary;

  /// Section headers above a group of cards ("Купоны", "Как это работает").
  /// Recedes to grey in light, but goes full white in dark.
  final Color textSection;

  /// Empty-field placeholders.
  final Color textPlaceholder;

  /// Timers and de-emphasised metadata.
  final Color textMuted;

  // ── Lines ─────────────────────────────────────────────────────────────────
  /// Input and card outlines. The old `grey`.
  final Color border;

  /// Row separator inside a card or list.
  final Color divider;

  /// Fill of a disabled button.
  final Color disabled;

  // ── Status ────────────────────────────────────────────────────────────────
  /// Errors, invalid input, destructive actions. Absorbs the old `primary2`,
  /// `errorColor` and `warningDark`.
  final Color error;

  /// Confirmed / complete. The old `greenHeadline`.
  final Color success;

  /// Border that cuts the little coloured icon badges out of the background.
  final Color badgeBorder;

  /// Inline text actions that aren't buttons — "Добавить фото".
  final Color link;

  // ── Aurora ────────────────────────────────────────────────────────────────
  /// The flat ground the four aurora glows are painted on. See
  /// `AuroraBackground` — the shop's page wash.
  final Color auroraBase;

  /// Top-left glow.
  final Color auroraOrchid;

  /// Top-right glow.
  final Color auroraBlush;

  /// Bottom-left glow.
  final Color auroraLilac;

  /// Bottom-right glow.
  final Color auroraMauve;

  static const light = AppColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brandPurple,
    onPrimary: AppColors.onBrand,
    scaffoldBg: AppColors.lightScaffold,
    canvas: AppColors.lightCanvas,
    pageBg: AppColors.lightCanvas,
    surface: AppColors.white,
    coinBand: AppColors.lightCoinBand,
    snowFlake: AppColors.lightSnowFlake,
    coinStage: AppColors.lightCoinStage,
    coinPanel: AppColors.white,
    trialBand: AppColors.lightTrialBand,
    discountBand: AppColors.lightDiscountBand,
    bottomBar: AppColors.white,
    progressTrack: AppColors.inkChip,
    control: AppColors.lightControl,
    controlBorder: AppColors.lightControlBorder,
    segmentTrack: AppColors.white,
    textPrimary: AppColors.ink,
    textSecondary: AppColors.lightTextSecondary,
    textSection: AppColors.inkMuted,
    textPlaceholder: AppColors.lightPlaceholder,
    textMuted: AppColors.textMuted,
    border: AppColors.lightBorder,
    divider: AppColors.lightDivider,
    disabled: AppColors.lightBorder,
    error: AppColors.error,
    success: AppColors.green,
    badgeBorder: AppColors.white,
    link: AppColors.lightPurple,
    auroraBase: AppColors.auroraBaseLight,
    auroraOrchid: AppColors.auroraOrchidLight,
    auroraBlush: AppColors.auroraBlushLight,
    auroraLilac: AppColors.auroraLilacLight,
    auroraMauve: AppColors.auroraMauveLight,
  );

  static const dark = AppColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.brandPurple,
    onPrimary: AppColors.onBrand,
    scaffoldBg: AppColors.ink,
    canvas: AppColors.darkCanvas,
    pageBg: AppColors.ink,
    surface: AppColors.darkSurface,
    coinBand: AppColors.darkCoinBand,
    snowFlake: AppColors.white,
    coinStage: AppColors.ink,
    coinPanel: AppColors.darkSurface,
    trialBand: AppColors.darkTrialBand,
    discountBand: AppColors.darkDiscountBand,
    bottomBar: AppColors.darkSurfaceRaised,
    progressTrack: AppColors.chipGrey,
    control: AppColors.darkControl,
    controlBorder: AppColors.darkControlBorder,
    segmentTrack: AppColors.darkControl,
    textPrimary: AppColors.white,
    textSecondary: AppColors.darkTextSecondary,
    textSection: AppColors.white,
    textPlaceholder: AppColors.darkPlaceholder,
    textMuted: AppColors.textMuted,
    border: AppColors.darkBorder,
    divider: AppColors.darkDivider,
    disabled: AppColors.darkControl,
    error: AppColors.error,
    success: AppColors.green,
    badgeBorder: AppColors.ink,
    link: AppColors.lightPurple,
    auroraBase: AppColors.auroraBaseDark,
    auroraOrchid: AppColors.auroraOrchidDark,
    auroraBlush: AppColors.auroraBlushDark,
    auroraLilac: AppColors.auroraLilacDark,
    auroraMauve: AppColors.auroraMauveDark,
  );

  bool get isDark => brightness == Brightness.dark;

  /// Status-bar / navigation-bar overlay style matching this theme.
  SystemUiOverlayStyle get overlayStyle => SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: scaffoldBg,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      );

  @override
  AppColorScheme copyWith({
    Brightness? brightness,
    Color? primary,
    Color? onPrimary,
    Color? scaffoldBg,
    Color? canvas,
    Color? pageBg,
    Color? surface,
    Color? coinBand,
    Color? snowFlake,
    Color? coinStage,
    Color? coinPanel,
    Color? trialBand,
    Color? discountBand,
    Color? bottomBar,
    Color? progressTrack,
    Color? control,
    Color? controlBorder,
    Color? segmentTrack,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSection,
    Color? textPlaceholder,
    Color? textMuted,
    Color? border,
    Color? divider,
    Color? disabled,
    Color? error,
    Color? success,
    Color? badgeBorder,
    Color? link,
    Color? auroraBase,
    Color? auroraOrchid,
    Color? auroraBlush,
    Color? auroraLilac,
    Color? auroraMauve,
  }) {
    return AppColorScheme(
      brightness: brightness ?? this.brightness,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      canvas: canvas ?? this.canvas,
      pageBg: pageBg ?? this.pageBg,
      surface: surface ?? this.surface,
      coinBand: coinBand ?? this.coinBand,
      snowFlake: snowFlake ?? this.snowFlake,
      coinStage: coinStage ?? this.coinStage,
      coinPanel: coinPanel ?? this.coinPanel,
      trialBand: trialBand ?? this.trialBand,
      discountBand: discountBand ?? this.discountBand,
      bottomBar: bottomBar ?? this.bottomBar,
      progressTrack: progressTrack ?? this.progressTrack,
      control: control ?? this.control,
      controlBorder: controlBorder ?? this.controlBorder,
      segmentTrack: segmentTrack ?? this.segmentTrack,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSection: textSection ?? this.textSection,
      textPlaceholder: textPlaceholder ?? this.textPlaceholder,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      disabled: disabled ?? this.disabled,
      error: error ?? this.error,
      success: success ?? this.success,
      badgeBorder: badgeBorder ?? this.badgeBorder,
      link: link ?? this.link,
      auroraBase: auroraBase ?? this.auroraBase,
      auroraOrchid: auroraOrchid ?? this.auroraOrchid,
      auroraBlush: auroraBlush ?? this.auroraBlush,
      auroraLilac: auroraLilac ?? this.auroraLilac,
      auroraMauve: auroraMauve ?? this.auroraMauve,
    );
  }

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      pageBg: Color.lerp(pageBg, other.pageBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      coinBand: Color.lerp(coinBand, other.coinBand, t)!,
      snowFlake: Color.lerp(snowFlake, other.snowFlake, t)!,
      coinStage: Color.lerp(coinStage, other.coinStage, t)!,
      coinPanel: Color.lerp(coinPanel, other.coinPanel, t)!,
      trialBand: Color.lerp(trialBand, other.trialBand, t)!,
      discountBand: Color.lerp(discountBand, other.discountBand, t)!,
      bottomBar: Color.lerp(bottomBar, other.bottomBar, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      control: Color.lerp(control, other.control, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      segmentTrack: Color.lerp(segmentTrack, other.segmentTrack, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textSection: Color.lerp(textSection, other.textSection, t)!,
      textPlaceholder: Color.lerp(textPlaceholder, other.textPlaceholder, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      badgeBorder: Color.lerp(badgeBorder, other.badgeBorder, t)!,
      link: Color.lerp(link, other.link, t)!,
      auroraBase: Color.lerp(auroraBase, other.auroraBase, t)!,
      auroraOrchid: Color.lerp(auroraOrchid, other.auroraOrchid, t)!,
      auroraBlush: Color.lerp(auroraBlush, other.auroraBlush, t)!,
      auroraLilac: Color.lerp(auroraLilac, other.auroraLilac, t)!,
      auroraMauve: Color.lerp(auroraMauve, other.auroraMauve, t)!,
    );
  }
}

extension AppColorSchemeX on BuildContext {
  /// The active colour roles. The single colour accessor in the app — the old
  /// `context.colors` and the injectable `DefaultThemeColors` both folded
  /// into this.
  AppColorScheme get colors =>
      Theme.of(this).extension<AppColorScheme>() ?? AppColorScheme.light;
}
