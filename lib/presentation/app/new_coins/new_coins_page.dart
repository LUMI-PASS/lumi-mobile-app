import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/sizedbox_extensions.dart';
import 'package:lumi_pass/common/extensions/date_extensions.dart';
import 'package:lumi_pass/common/extensions/theme_extensions.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/base_app_bar.dart';
import 'package:lumi_pass/common/widget/coin_amount.dart';
import 'package:lumi_pass/common/widget/new_coin_price.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';
import 'package:lumi_pass/data/api_model/order/order_model.dart';
import 'package:lumi_pass/data/service/store_review_service.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/domain/repo/new_coins/new_coins_repository.dart';
import 'package:lumi_pass/presentation/app/cubit/app_cubit.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_history_page.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_checkout_page.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_faq_page.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_purchase_controller.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_success_page.dart';
import 'package:lumi_pass/presentation/app/new_coins/widgets/new_coins_widgets.dart';

/// The "Lumi Coin" screen: what the buyer holds, when it expires, and the
/// shelf — main packs, extra packs and loose coins.
///
/// Lumi Coin is NOT the cashback wallet: it is bought with money in packs and
/// pays for an activity booking outright, instead of money.
///
/// The payment half is deliberately the code the "Lumi Start" packet screen
/// runs: `showPaymentChooser` for the rail, `showCardOtpSheet` for a card, and
/// a poll on app-resume for the redirect rails. A second implementation of any
/// of those is a second set of payment bugs.
@RoutePage()
class NewCoinsPage extends StatefulWidget {
  const NewCoinsPage({
    super.key,
    this.topUpFor,
    this.returnOnPurchase = false,
    this.isIntro = false,
  });

  /// Opened because a booking is this many coins short. The shelf then holds
  /// only the packs that cover the gap, from the cheapest up — coins are
  /// always bought as a whole pack, never the exact few missing:
  ///
  /// * no live main pack (never bought one, or it has expired): main packs;
  /// * a live main pack: extra packs, or the main packs when no extra is big
  ///   enough.
  ///
  /// When no pack at all is big enough the screen says so instead.
  final int? topUpFor;

  /// Close the screen once a purchase succeeds, instead of staying on the
  /// shelf. Set by a caller the buyer wants to get back to — a booking that
  /// was one top-up short of being paid.
  final bool returnOnPurchase;

  /// Shown once, as a full-screen introduction to the tariffs, after the user
  /// has explored a detail page and searched or filtered (see
  /// `showTariffsIntroIfDue`). The shelf is the
  /// same; only its frame changes: a heading and a ✕ at the top right instead
  /// of the back and balance pills, and the
  /// screen closes itself after a purchase, or when there is nothing to show
  /// rather than greeting a new user with an empty state.
  final bool isIntro;

  @override
  State<NewCoinsPage> createState() => _NewCoinsPageState();
}

class _NewCoinsPageState extends State<NewCoinsPage> {
  final NewCoinsRepository _repo = getIt<NewCoinsRepository>();

  NewCoinCatalogue _catalogue = NewCoinCatalogue.empty;
  NewCoinBalance _balance = NewCoinBalance.empty;
  bool _isLoading = true;
  bool _failed = false;

  /// Runs a purchase from Buy to coins on the balance — the same controller
  /// the booking screen tops up with.
  late final NewCoinsPurchaseController _buyer = NewCoinsPurchaseController(
    host: this,
    notify: () => setState(() {}),
    onPaid: _finishSuccess,
    onError: _showError,
    // The shelf on screen is out of date — a main pack lapsed, or a pack was
    // withdrawn. Refresh it under the message.
    onShelfStale: _load,
  );

  /// [NewCoinPurchase.key] of the purchase in flight, or null. One at a time:
  /// every other buy button is inert while it is set.
  String? get _purchasing => _buyer.purchasing;

  /// Id of the pack the buy bar pays for — whichever card of the carousel is
  /// in front.
  String? _selectedId;

  /// Narrower than the screen, so the neighbouring packs' cards peek in.
  final PageController _pageController = PageController(viewportFraction: 0.86);

  @override
  void initState() {
    super.initState();
    _buyer.attach();
    _load();
  }

  @override
  void dispose() {
    _buyer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _failed = false;
    });
    // Keeps the app-wide balance (profile tile, booking option) in step with
    // what this screen is about to show. Not awaited — it swallows its own
    // failures and this screen reads its own copy below.
    getIt<AppCubit>().syncNewCoins();
    try {
      final results = await Future.wait([
        _repo.getCatalogue(),
        // A balance that cannot be read is an empty one, not a broken screen:
        // the shelf is still worth showing.
        _repo.getBalance().catchError((_) => NewCoinBalance.empty),
      ]);
      if (!mounted) return;
      setState(() {
        _catalogue = results[0] as NewCoinCatalogue;
        _balance = results[1] as NewCoinBalance;
        // Keep the pick across a reload when that pack is still on the shelf.
        if (_selectedPack == null) _selectedId = _defaultPick()?.id;
      });
      _showSelectedCard();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    // The intro is an invitation, not a destination: with nothing to offer it
    // steps aside instead of showing the "unavailable" screen to a new user.
    if (mounted &&
        widget.isIntro &&
        (_failed || (!_catalogue.isOnSale && _balance.balance <= 0))) {
      _close();
    }
  }

  /// Leaves the intro. Through the Navigator: the intro is a pageless route
  /// pushed with `pushWidget` (see `showTariffsIntroIfDue`).
  void _close([bool? result]) => Navigator.of(context).maybePop(result);

  /// The shelf, in carousel order — the tariffs, which are the main packs
  /// alone. Extra packs are a top-up, not a tariff: they are offered in the
  /// hand-off from a booking that is short, never browsed here.
  ///
  /// For that top-up, only the packs covering the gap — see
  /// [NewCoinCatalogue.topUpPacks], which still reaches for the extras.
  List<NewCoinPack> get _shelf => widget.topUpFor != null
      ? _catalogue.topUpPacks(widget.topUpFor!)
      : _catalogue.main;

  /// Brings the carousel to the selected pack once it has been laid out — the
  /// top-up hand-off opens on a pack that is rarely the first card.
  void _showSelectedCard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      final index = _shelf.indexWhere((p) => p.id == _selectedId);
      if (index > 0) _pageController.jumpToPage(index);
    });
  }

  /// Where "change subscription" on the live tariff's card takes the shelf:
  /// the next main pack after it, or the one before when it is the last.
  /// Null when there is no other main pack to change to.
  int? _otherPlanIndex(List<NewCoinPack> shelf, int active) {
    bool isMain(int i) => _catalogue.main.any((p) => p.id == shelf[i].id);
    for (var i = active + 1; i < shelf.length; i++) {
      if (isMain(i)) return i;
    }
    for (var i = active - 1; i >= 0; i--) {
      if (isMain(i)) return i;
    }
    return null;
  }

  /// The main pack whose coin is cheapest — the one worth a badge. Null when
  /// there is nothing to compare it with.
  String? get _bestOfferId {
    if (_catalogue.main.length < 2) return null;
    NewCoinPack? best;
    for (final p in _catalogue.main) {
      final perCoin = p.pricePerCoin ?? 0;
      if (perCoin <= 0) continue;
      if (best == null || perCoin < (best.pricePerCoin ?? 0)) best = p;
    }
    return best?.id;
  }

  /// The main pack the buyer holds right now — their tariff — when it is
  /// still on the shelf.
  NewCoinPack? get _currentPack {
    final id = _balance.activeMainPackId;
    if (id == null) return null;
    for (final p in _catalogue.main) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// With a live tariff another main pack is a change of tariff, not a
  /// second purchase — the server carries the unspent coins over onto it.
  bool _isChange(NewCoinPack pack) =>
      _balance.hasActiveMain &&
      pack.id != _balance.activeMainPackId &&
      _catalogue.main.any((p) => p.id == pack.id);

  /// The pack the Buy button starts on. For a top-up, the cheapest pack that
  /// covers the gap — the first of [NewCoinCatalogue.topUpPacks] — so the default purchase is
  /// the smallest one that lets the booking go through. Otherwise the buyer's
  /// own live tariff, so the screen opens on what they have — its card says
  /// "current" and the next one up is a swipe away — or, with none, the first
  /// main pack.
  NewCoinPack? _defaultPick() {
    final missing = widget.topUpFor;
    if (missing != null) {
      final covering = _catalogue.topUpPacks(missing);
      return covering.isEmpty ? null : covering.first;
    }
    final current = _currentPack;
    if (current != null) return current;
    return _catalogue.main.isEmpty ? null : _catalogue.main.first;
  }

  NewCoinPack? get _selectedPack {
    for (final pack in _shelf) {
      if (pack.id == _selectedId) return pack;
    }
    return null;
  }

  // ── Buying ─────────────────────────────────────────────────────────────────

  /// A pack opens its own checkout page, which is where a promocode goes; the
  /// page comes back with the paid order, and the success screen follows.
  Future<void> _buy(NewCoinPurchase purchase) async {
    final pack = purchase.pack;
    final paid = await Navigator.of(context).push<NewCoinsCheckoutResult>(
      MaterialPageRoute(
        builder: (_) => NewCoinsCheckoutPage(
          pack: pack,
          tone: _toneOf(pack),
          // The pack lapsed or was withdrawn while it was being checked out.
          onShelfStale: _load,
        ),
      ),
    );
    // Backing out changes nothing, so the shelf is left exactly as it was —
    // reloading it here flashed the loading screen on every Back.
    if (!mounted || paid == null) return;
    await _finishSuccess(paid.purchase, paid.checkout);
  }

  /// Hands off to the success screen, then either returns to whoever opened
  /// this screen or reloads the shelf with the new balance on it.
  Future<void> _finishSuccess(
    NewCoinPurchase purchase,
    CheckoutResult result,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NewCoinsSuccessPage(
          coins: purchase.coins,
          tone: _toneOf(purchase.pack),
        ),
      ),
    );
    if (!mounted) return;
    // A pack bought and celebrated is a good moment to ask about the app —
    // unless it was a top-up in the middle of a booking: the buyer is about to
    // pay for that booking, and its own success screen asks instead.
    if (!widget.returnOnPurchase) {
      StoreReviewService.instance.maybeAsk(trigger: 'coins_bought');
    }
    if (widget.isIntro) {
      _close(true);
      return;
    }
    if (widget.returnOnPurchase) {
      context.router.maybePop(true);
      return;
    }
    // The tariff just bought is now the current one: let the reload open on
    // the next one up instead of keeping it in front.
    _selectedId = null;
    await _load();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, maxLines: 3),
        backgroundColor: context.colors.error,
      ),
    );
  }

  /// The tone [pack] is shown in: main packs take theirs by shelf position,
  /// extras share one.
  NewCoinTone _toneOf(NewCoinPack pack) {
    final index = _catalogue.main.indexWhere((p) => p.id == pack.id);
    return index < 0 ? NewCoinTone.extra : NewCoinTone.main(index);
  }

  /// Where the carousel is, as a fraction between cards — [fallback] until it
  /// has been laid out.
  double _pageOr(int fallback) {
    if (_pageController.hasClients && _pageController.position.haveDimensions) {
      return _pageController.page ?? fallback.toDouble();
    }
    return fallback.toDouble();
  }

  /// The first-pack "+N Lumi Coin" gift [pack] comes with: main packs only,
  /// for as long as the server offers it and its deadline, if any, is ahead.
  int _giftOf(NewCoinPack pack) {
    if (!_catalogue.main.any((p) => p.id == pack.id)) return 0;
    final endsAt = _catalogue.firstPackBonusEndsAt;
    if (endsAt != null && !endsAt.isAfter(DateTime.now())) return 0;
    return _catalogue.firstPackBonus;
  }

  /// What buying [pack] gives, row by row. A figure the server did not send
  /// is left out of its row.
  ///
  /// The first-pack gift is not a row: it is the "+N" beside the coin count,
  /// see [_giftOf]. Its timer is on Home, not here.
  List<NewCoinFeature> _featuresOf(NewCoinPack pack) {
    final isMain = _catalogue.main.any((p) => p.id == pack.id);

    final branches = _catalogue.reach.branches;

    // How many coins and for how long are in the header already; a row says
    // what the family gets out of them.
    return [
      NewCoinFeature(
        icon: Icons.palette_outlined,
        title: 'new_coins_feat_choose_title'.tr(),
        body: branches > 0
            ? 'new_coins_feat_choose_body'.tr(args: ['$branches'])
            : 'new_coins_feat_choose_body_plain'.tr(),
      ),
      NewCoinFeature(
        icon: Icons.family_restroom_rounded,
        title: 'new_coins_feat_kids_title'.tr(),
        body: 'new_coins_feat_kids_body'.tr(),
      ),
      if (isMain)
        NewCoinFeature(
          icon: Icons.autorenew_rounded,
          title: 'new_coins_feat_carry_title'.tr(),
          body: pack.validDays > 0
              ? 'new_coins_feat_carry_body_days'.tr(args: ['${pack.validDays}'])
              : 'new_coins_feat_carry_body'.tr(),
        )
      else
        NewCoinFeature(
          icon: Icons.add_circle_outline_rounded,
          title: 'new_coins_feat_extra_title'.tr(),
          body: 'new_coins_feat_extra_body'.tr(),
        ),
    ];
  }

  /// "About 4 sports classes or 3 playground visits" for [pack]'s coins. When
  /// that is not known, the pack's own description, or what coins are for.
  String _worthOf(NewCoinPack pack) {
    final visits = _catalogue.reach.visitsFor(pack.coins);
    if (visits == null) {
      return pack.description ?? 'new_coins_hero_subtitle'.tr();
    }
    return 'new_coins_worth'.tr(args: ['${visits.sport}', '${visits.play}']);
  }

  @override
  Widget build(BuildContext context) {
    // Not read, only listened to: it changes when the gift's time runs out,
    // which is what takes the gift off a shelf that is already open.
    watchNewCoins(context);
    final c = context.colors;
    // Nothing on the shelf and nothing held: the feature is not live for this
    // user, and a deep link here lands on the empty state rather than on a
    // screen of headings with nothing under them.
    final empty = !_catalogue.isOnSale && _balance.balance <= 0;
    // The shelf is both the Тарифы tab and a pushed screen (the profile tile,
    // the home balance pill, a booking that is short). As a tab it is a root
    // with nothing behind it, so the back pill is left off.
    //
    // Asked of the router's TYPE, not `canPop()`: from inside a tab that walks
    // up to the root router, which answers true whenever anything at all sits
    // above the tabs — a sheet, a dialog, a page still animating out — and the
    // pill then showed on the tab until the next rebuild.
    //
    // The intro never asks: it sits on the root stack, where `canPop` is
    // true, but its way out is the ✕ — never a back pill beside it.
    final isTab = !widget.isIntro && context.router is TabsRouter;
    final canPop = !widget.isIntro && !isTab && context.router.canPop();

    // Loading wears the shelf's own stage — the wash, the back pill, the Buy
    // bar's place — so the packs arrive into the screen that was already
    // there, rather than a light list of blocks flipping to a dark showcase.
    if (_isLoading) {
      return _NewCoinsLoading(
        onBack: canPop ? () => context.router.maybePop() : null,
        // The way out is there from the first frame, not only once the shelf
        // has arrived.
        onClose: widget.isIntro ? _close : null,
      );
    }

    if (_failed || empty) {
      return Scaffold(
        backgroundColor: c.pageBg,
        appBar: BaseAppBar(
          title: 'new_coins_title'.tr(),
          leading: isTab ? const SizedBox.shrink() : null,
        ),
        body: _NewCoinsUnavailable(onRetry: _load),
      );
    }

    final shelf = _shelf;
    // A top-up with no pack at all big enough for the gap: say so,
    // rather than a shelf of packs that would still leave the booking short.
    if (shelf.isEmpty && widget.topUpFor != null) {
      return Scaffold(
        backgroundColor: c.pageBg,
        appBar: BaseAppBar(title: 'new_coins_title'.tr()),
        body: const _NoFittingPack(),
      );
    }
    final pack = _selectedPack;
    final busy = _purchasing != null;
    final selected = shelf.indexWhere((p) => p.id == _selectedId);
    final active = selected < 0 ? 0 : selected;
    final tones = [for (final p in shelf) _toneOf(p)];
    final top = MediaQuery.of(context).viewPadding.top;

    // The shelf is a showcase: each pack's colour washes off the top edge
    // onto the stage, with paper panels under it. Stage and panels follow the
    // theme (`coinStage` / `coinPanel`); the pack's tone is the same in both.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.colors.overlayStyle,
      child: Scaffold(
        backgroundColor: context.colors.coinStage,
        body: Stack(
          children: [
            // The wash follows the swipe, blending from one pack's colour
            // into the next rather than snapping when the page settles.
            if (tones.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _pageController,
                    builder: (_, __) {
                      final page =
                          _pageOr(active).clamp(0.0, tones.length - 1.0);
                      final from = page.floor();
                      final to = page.ceil();
                      return NewCoinsBackdrop(
                        tone: NewCoinTone.lerp(
                          tones[from],
                          tones[to],
                          page - from,
                        ),
                      );
                    },
                  ),
                ),
              ),
            // ONE vertical scroll for the whole shelf, with the pager inside
            // it — so the pack in front and the neighbours peeking in at
            // the edges move up and down as a single sheet.
            Positioned.fill(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  top: top + 52.h,
                  // Clears the buy bar, so the last row can be scrolled out
                  // from under it. `padding`, not `viewPadding`: on the
                  // Тарифы tab the tabs scaffold runs `extendBody: true`,
                  // which reports the nav pill's height here, so the bar —
                  // and this inset above it — clear the pill too.
                  // 195, not 150: the FAQ pill sits over Buy too.
                  bottom: MediaQuery.of(context).padding.bottom + 195.h,
                ),
                child: Stack(
                  children: [
                    // A PageView has no height of its own. Every page is
                    // laid out here, unseen, on top of one another, so the
                    // stack — and the pager filling it — is as tall as the
                    // tallest pack.
                    TickerMode(
                      enabled: false,
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0,
                            child: Stack(
                              children: [
                                for (var i = 0; i < shelf.length; i++)
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: FractionallySizedBox(
                                      widthFactor:
                                          _pageController.viewportFraction,
                                      child: _packPage(
                                        shelf[i],
                                        i,
                                        tones[i],
                                        active,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: shelf.length,
                        // Swiping to a pack is choosing it. Locked while a
                        // purchase is in flight, so the button cannot
                        // change subject under it.
                        physics:
                            busy ? const NeverScrollableScrollPhysics() : null,
                        onPageChanged: (i) =>
                            setState(() => _selectedId = shelf[i].id),
                        itemBuilder: (_, i) => Align(
                          alignment: Alignment.topCenter,
                          child: _packPage(shelf[i], i, tones[i], active),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // One action: the pack in front and Buy. The rail is asked for
            // when Buy is pressed, not chosen up here as a second decision.
            if (pack != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: NewCoinsBuyBar(
                  tone: tones[active],
                  price: pack.price,
                  isCurrent: pack.id == _currentPack?.id,
                  onChangePlan: _otherPlanIndex(shelf, active) == null
                      ? null
                      : () => _pageController.animateToPage(
                            _otherPlanIndex(shelf, active)!,
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                          ),
                  label: _isChange(pack) ? 'new_coins_change_btn'.tr() : null,
                  isLoading: _purchasing == pack.id,
                  onBuy: busy ? null : () => _buy(NewCoinPurchase.pack(pack)),
                  onHelp: _openFaq,
                  dots: shelf.length > 1
                      ? NewCoinsDots(count: shelf.length, active: active)
                      : null,
                ),
              ),
            Positioned(
              top: top + 8.h,
              left: 16.w,
              right: 16.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: widget.isIntro
                    ? [
                        Expanded(child: _IntroHeading()),
                        12.kw,
                        _IntroClose(onTap: _close),
                      ]
                    : [
                        if (canPop)
                          _TopPill(
                            onTap: () => context.router.maybePop(),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 20.w,
                              color: context.colors.textPrimary,
                            ),
                          )
                        else
                          // `spaceBetween` still pushes the balance to the right
                          // edge, where it sits whether or not the pill is there.
                          const SizedBox.shrink(),
                        // What the buyer holds, and the way to the deadlines and
                        // the history behind it — off the shelf, which is for
                        // choosing a pack and nothing else.
                        _TopPill(
                          onTap: _openMine,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CoinAmount(
                                amount: _balance.balance,
                                style: AppText.semibold14,
                                color: context.colors.textPrimary,
                              ),
                              2.kw,
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18.w,
                                color: context.colors.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One pack's page: its header, then what is in it. It does not scroll —
  /// the shelf around the pager does.
  Widget _packPage(
    NewCoinPack pack,
    int index,
    NewCoinTone tone,
    int active,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Only the pack in front has a header: a neighbour's would be cut
          // in half by the screen edge, so it fades out with distance and
          // leaves just its card peeking in.
          AnimatedBuilder(
            animation: _pageController,
            builder: (_, child) => Opacity(
              opacity:
                  (1 - (_pageOr(active) - index).abs() * 1.8).clamp(0.0, 1.0),
              child: child,
            ),
            child: NewCoinPackHeader(
              pack: pack,
              tone: tone,
              isBestOffer: pack.id == _bestOfferId,
              isCurrent: pack.id == _currentPack?.id,
              giftCoins: _giftOf(pack),
            ),
          ),
          20.kh,
          NewCoinPackFeatures(
            tone: tone,
            title: 'new_coins_enough_for'.tr(args: [pack.coins.toGrouped()]),
            subtitle: _worthOf(pack),
            features: _featuresOf(pack),
          ),
        ],
      ),
    );
  }

  /// The buy bar's "How do coins work?": the coin questions on a screen of
  /// their own, laid out like the profile FAQ — the shelf stays the packs.
  void _openFaq() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NewCoinsFaqPage()),
    );
  }

  /// What the buyer holds: the balance, the deadlines behind it, and under
  /// them every movement that led there — in a sheet over the shelf.
  void _openMine() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (sheetContext, scroll) {
          final c = sheetContext.colors;
          return Container(
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: ListView(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 32.h),
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                18.kh,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'new_coins_tab_mine'.tr(),
                        style: AppText.bold18.copyWith(color: c.textPrimary),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(sheetContext).pop(),
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: c.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                12.kh,
                NewCoinsBalanceCard(balance: _balance),
                20.kh,
                Text(
                  'new_coins_history'.tr(),
                  style: AppText.bold18.copyWith(color: c.textPrimary),
                ),
                12.kh,
                const NewCoinsHistoryList(),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A translucent control floating over the wash at the top of the shelf.
///
/// Translucent paper with a hairline of the stage's ink, so it holds against
/// the wash in either theme — a plain white scrim on the pale light wash is
/// not a control, it is a smudge.
class _TopPill extends StatelessWidget {
  const _TopPill({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40.w,
        constraints: BoxConstraints(minWidth: 40.w),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.coinPanel.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(40.r),
          border: Border.all(
              color: context.colors.textPrimary.withValues(alpha: 0.08)),
        ),
        child: child,
      ),
    );
  }
}

/// The intro's ✕: a small bare glyph, no pill behind it. The tap area stays
/// finger-sized (40×40) even though the mark itself is small.
class _IntroClose extends StatelessWidget {
  const _IntroClose({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).closeButtonTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 40.w,
          height: 40.w,
          child: Align(
            alignment: Alignment.centerRight,
            child: Icon(
              Icons.close_rounded,
              size: 22.w,
              color: context.colors.textPrimary.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sign-up intro's heading, in the top row beside its ✕ — where the
/// back pill sits on the ordinary shelf.
class _IntroHeading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'new_coins_intro_title'.tr(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.heading20.copyWith(color: context.colors.textPrimary),
    );
  }
}

/// The shelf while it loads: the stage and its wash exactly as the loaded
/// screen draws them, with the first pack's page sketched in shimmer — the
/// coin, the name and price, the pill, the "what's in the pack" card and the
/// Buy button.
///
/// The shapes are translucent INK and breathe rather than sweep: a shimmer
/// repaints its child in its own opaque colours, which would cut flat blocks
/// out of the wash this screen is about.
class _NewCoinsLoading extends StatefulWidget {
  const _NewCoinsLoading({this.onBack, this.onClose});

  /// Null on the Тарифы tab, where the shelf is a root and has nothing behind
  /// it — the pill is then left off entirely.
  final VoidCallback? onBack;

  /// Set on the sign-up intro: a ✕ takes the balance pill's place.
  final VoidCallback? onClose;

  @override
  State<_NewCoinsLoading> createState() => _NewCoinsLoadingState();
}

class _NewCoinsLoadingState extends State<_NewCoinsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _pulse = Tween(begin: 0.45, end: 1.0)
      .animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onBack = widget.onBack;
    final top = MediaQuery.of(context).viewPadding.top;
    // See the loaded screen's buy bar: `padding` carries the nav pill's
    // height on the Тарифы tab, `viewPadding` would not.
    final bottom = MediaQuery.of(context).padding.bottom;
    // The first main pack leads the shelf, so its tone is the one the loaded
    // screen most often opens on.
    final tone = NewCoinTone.main(0);
    // Both ghosts are the theme's own ink, on the stage and on the panels.
    // The stage one is the heavier of the two: it has to hold against the
    // pack's wash as well as against the stage.
    final ghost = context.colors.textPrimary.withValues(alpha: 0.14);
    final ghostOnPanel = context.colors.textPrimary.withValues(alpha: 0.10);

    Widget bar(double width, double height, {Color? color}) => Container(
          width: width.w,
          height: height.h,
          decoration: BoxDecoration(
            color: color ?? ghost,
            borderRadius: BorderRadius.circular(height.h),
          ),
        );

    // A feature row's stand-in — always inside a panel. The
    // loaded row is a title, a two-line sentence and, on most rows, a chip
    // with the figure: all three are ghosted, or the card comes out a third
    // shorter than the one that replaces it.
    Widget row({bool chip = true}) => Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(
            children: [
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(
                  color: ghostOnPanel,
                  shape: BoxShape.circle,
                ),
              ),
              14.kw,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(150, 14, color: ghostOnPanel),
                  9.kh,
                  bar(220, 10, color: ghostOnPanel),
                  7.kh,
                  bar(120, 10, color: ghostOnPanel),
                  if (chip) ...[
                    10.kh,
                    bar(92, 22, color: ghostOnPanel),
                  ],
                ],
              ),
            ],
          ),
        );

    // The "what's in the pack" card: a frame in a pack's colour around two
    // white panels. [frame] stands in for the loaded card's tone gradient.
    Widget card(Color frame) => Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: frame,
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: context.colors.coinPanel,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: ghostOnPanel,
                        shape: BoxShape.circle,
                      ),
                    ),
                    12.kw,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(150, 14, color: ghostOnPanel),
                        8.kh,
                        bar(210, 10, color: ghostOnPanel),
                        6.kh,
                        bar(180, 10, color: ghostOnPanel),
                      ],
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
                  children: [row(), row(), row(chip: false), row()],
                ),
              ),
            ],
          ),
        );

    // One carousel card is 86% of the screen, with 6 of padding inside it.
    final side = 0.07.sw + 6.w;
    // The header, piece by piece at the loaded header's own heights, so the
    // card under it — and the neighbour's card beside that — land where the
    // real ones will.
    final header = Column(
      children: [
        // The coin, in the box NewCoinArt gives it, tinted in the pack's colour
        // like the glow it stands in for.
        SizedBox(
          height: 168.w,
          child: Center(
            child: Container(
              width: 132.w,
              height: 132.w,
              decoration: BoxDecoration(
                color: tone.accent.withValues(alpha: 0.26),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        8.kh,
        SizedBox(height: 38.h, child: Center(child: bar(120, 28))),
        4.kh,
        SizedBox(height: 20.h, child: Center(child: bar(124, 14))),
        14.kh,
        // The "40 coins · 30 days" pill is paper on the wash.
        Container(
          width: 150.w,
          height: 38.h,
          decoration: BoxDecoration(
            color: context.colors.coinPanel.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(40.r),
          ),
          alignment: Alignment.center,
          child: bar(100, 12, color: ghostOnPanel),
        ),
        20.kh,
      ],
    );
    final headerHeight = 168.w + 8.h + 38.h + 4.h + 20.h + 14.h + 38.h + 20.h;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.colors.overlayStyle,
      child: Scaffold(
        backgroundColor: context.colors.coinStage,
        body: Stack(
          children: [
            Positioned.fill(child: NewCoinsBackdrop(tone: tone)),
            Positioned.fill(
              child: FadeTransition(
                opacity: _pulse,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  // The loaded page's own inset under the top pills.
                  padding: EdgeInsets.only(top: top + 52.h),
                  child: Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: side),
                        child: Column(
                          children: [
                            header,
                            card(tone.accent.withValues(alpha: 0.42)),
                          ],
                        ),
                      ),
                      // The next pack's card, peeking in at the right edge as
                      // it does once the shelf has loaded.
                      Positioned(
                        top: headerHeight,
                        left: 0.93.sw + 6.w,
                        width: 0.86.sw - 12.w,
                        child: card(
                          NewCoinTone.main(1).accent.withValues(alpha: 0.42),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Where the Buy bar will be: its fade to the stage colour, the
            // carousel's dots, and the button in the pack's colour.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(16.w, 36.h, 16.w, 16.h + bottom),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.32, 1],
                    colors: [
                      context.colors.coinStage.withValues(alpha: 0),
                      context.colors.coinStage.withValues(alpha: 0.94),
                      context.colors.coinStage,
                    ],
                  ),
                ),
                child: FadeTransition(
                  opacity: _pulse,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Container(
                              width: 8.w,
                              height: 8.w,
                              margin: EdgeInsets.symmetric(horizontal: 3.w),
                              decoration: BoxDecoration(
                                color: ghost,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      14.kh,
                      Container(
                        height: 58.h,
                        decoration: BoxDecoration(
                          color: tone.accent.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.onClose != null)
              Positioned(
                top: top + 8.h,
                left: 16.w,
                right: 16.w,
                child: Row(
                  children: [
                    Expanded(child: _IntroHeading()),
                    12.kw,
                    _IntroClose(onTap: widget.onClose!),
                  ],
                ),
              )
            else
              // The balance pill at the top right — always there once loaded.
              Positioned(
                top: top + 8.h,
                right: 16.w,
                child: FadeTransition(
                  opacity: _pulse,
                  child: Container(
                    width: 78.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colors.coinPanel.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(40.r),
                      border: Border.all(
                          color: context.colors.textPrimary
                              .withValues(alpha: 0.08)),
                    ),
                    child: bar(44, 12, color: ghostOnPanel),
                  ),
                ),
              ),
            if (onBack != null)
              Positioned(
                top: top + 8.h,
                left: 16.w,
                child: _TopPill(
                  onTap: onBack,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20.w,
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nothing on sale, or the shelf could not be loaded. Says so and offers the
/// one thing that can help: looking again.
class _NewCoinsUnavailable extends StatelessWidget {
  const _NewCoinsUnavailable({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Assets.images.empty.image(width: 140.w),
            16.kh,
            Text(
              'new_coins_empty_title'.tr(),
              textAlign: TextAlign.center,
              style: AppText.semibold16.copyWith(color: c.textPrimary),
            ),
            8.kh,
            Text(
              'new_coins_empty_body'.tr(),
              textAlign: TextAlign.center,
              style: AppText.regular14.copyWith(color: c.textSecondary),
            ),
            20.kh,
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(44.r),
                ),
                child: Text(
                  'retry'.tr(),
                  style: AppText.medium14.copyWith(color: c.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A booking is short by more coins than any pack it may be topped up with
/// holds. Nothing to buy here — the buyer goes back and books fewer tickets.
class _NoFittingPack extends StatelessWidget {
  const _NoFittingPack();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Assets.images.empty.image(width: 140.w),
            16.kh,
            Text(
              'new_coins_no_fitting_pack_title'.tr(),
              textAlign: TextAlign.center,
              style: AppText.semibold16.copyWith(color: c.textPrimary),
            ),
            8.kh,
            Text(
              'new_coins_no_fitting_pack_body'.tr(),
              textAlign: TextAlign.center,
              style: AppText.regular14.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
