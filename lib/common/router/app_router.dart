import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart' hide CupertinoPageTransition;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lumi_pass/common/router/initial_guard.dart';
import 'package:lumi_pass/data/api_model/class_full/class_full_model.dart';
import 'package:lumi_pass/data/api_model/home_model/home_model.dart';
import 'package:lumi_pass/data/api_model/order/order_model.dart';
// ShopCheckoutRoute carries a ShopProduct — the generated part file names the
// type but, being a part, imports nothing of its own.
import 'package:lumi_pass/data/api_model/shop/shop_product.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';
import 'package:lumi_pass/presentation/app/home/family_event/family_event_page.dart';
import 'package:lumi_pass/presentation/app/home/family_event/family_events_page.dart';
import 'package:lumi_pass/presentation/app/connection_error/connection_error_page.dart';
import 'package:lumi_pass/presentation/app/home/booking_complete/booking_complete_page.dart';
import 'package:lumi_pass/presentation/app/home/branch_detail/branch_detail_page.dart';
import 'package:lumi_pass/presentation/app/home/unclaimed_centre/unclaimed_centre_page.dart';
import 'package:lumi_pass/data/api_model/unclaimed_centre/unclaimed_centre.dart';
import 'package:lumi_pass/presentation/app/home/class_detail/class_detail_page.dart';
import 'package:lumi_pass/presentation/app/home/class_detail/widgets/booking_page.dart';
import 'package:lumi_pass/presentation/app/home/see_all/classes_grid_page.dart';
import 'package:lumi_pass/presentation/app/home/see_all/interests_grid_page.dart';
import 'package:lumi_pass/presentation/app/main/main_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/calendar/calendar_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/home/home_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/map/map_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/profile/profile_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/branches_map_page.dart';
// The map and list routes take a SearchHandoff — named by the generated part
// file, which imports nothing of its own.
import 'package:lumi_pass/presentation/app/main/subscreens/search/cubit/search_cubit.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/saved_activities_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/search_categories_page.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/search/search_discovery_page.dart';
// SearchPage (Учреждения) is off the bottom nav for now, but it is still a
// @RoutePage, so the generated part file names it and needs this import.
import 'package:lumi_pass/presentation/app/main/subscreens/search/search_page.dart';
// SearchDiscoveryRoute takes an ActivityKind — the generated part file names
// the type but, being a part, imports nothing of its own.
import 'package:lumi_pass/presentation/app/main/subscreens/search/widgets/filter_bottom_sheet.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/shorts/shorts_page.dart';
import 'package:lumi_pass/presentation/app/profile/children/child_detail_page.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_page.dart';
import 'package:lumi_pass/presentation/app/promo/aksiya_page.dart';
import 'package:lumi_pass/presentation/app/profile/documents/documents_page.dart';
import 'package:lumi_pass/presentation/app/profile/language/change_language_page.dart';
import 'package:lumi_pass/presentation/app/profile/profile_detail/profile_detail_page.dart';
import 'package:lumi_pass/presentation/app/shop/shop_checkout_page.dart';
import 'package:lumi_pass/presentation/app/shop/shop_delivery_point_page.dart';
import 'package:lumi_pass/presentation/app/shop/shop_order_page.dart';
import 'package:lumi_pass/presentation/app/shop/shop_page.dart';
import 'package:lumi_pass/presentation/app/shop/shop_product_page.dart';
import 'package:lumi_pass/presentation/auth/login/login_page.dart';
import 'package:lumi_pass/presentation/auth/register/register_page.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_login_page.dart';
import 'package:lumi_pass/presentation/auth/verify/verify_page.dart';
import 'package:lumi_pass/presentation/start/onboard/onboard_page.dart';
import 'package:lumi_pass/presentation/start/welcome/welcome_page.dart';

import '../../data/api_model/child_model/child_model.dart';
import '../../data/api_model/order/user_order.dart';
import '../../domain/repo/courses/courses_api.dart';
import '../../presentation/app/profile/attendance/attendance_detail_page.dart';
import '../../presentation/app/profile/attendance/attendance_history_page.dart';
import '../../presentation/app/profile/cards/my_cards_page.dart';
import '../../presentation/app/profile/children/add_child_page.dart';
import '../../presentation/app/profile/faq/faq_page.dart';
import '../../presentation/app/profile/my_bookings/my_bookings_page.dart';
import '../../presentation/app/profile/referral/referral_page.dart';
import '../../presentation/app/profile/wallet/wallet_page.dart';
import '../../presentation/app/main/subscreens/calendar/widget/schedule_detail_page.dart';
import '../../presentation/app/main/subscreens/calendar/widget/ticket_receipt_page.dart';
import '../../presentation/app/checkin/checkin_page.dart';
import '../../presentation/app/checkin/qr_scanner_page.dart';
import '../../presentation/app/main/subscreens/calendar/widget/fiscal_receipt_page.dart';
import '../../presentation/app/notifications/notifications_page.dart';
import 'empty_route.dart';

part 'app_router.gr.dart';

/// Fade transition for web (fast), slide for mobile.
Widget _webTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (kIsWeb) return FadeTransition(opacity: animation, child: child);
  final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
      .chain(CurveTween(curve: Curves.fastOutSlowIn));
  return SlideTransition(position: animation.drive(tween), child: child);
}

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends _$AppRouter {
  @override
  RouteType get defaultRouteType => kIsWeb
      ? const RouteType.custom(
          transitionsBuilder: _webTransition,
          durationInMilliseconds: 120,
          reverseDurationInMilliseconds: 100,
        )
      : const RouteType.cupertino();

  @override
  final List<AutoRoute> routes = [
    AutoRoute(
      page: EmptyRouterRoute.page,
      path: '/',
      guards: [InitialGuard()],
    ),

    /// Auth
    AutoRoute(page: LoginRoute.page),
    AutoRoute(page: RegisterRoute.page),
    AutoRoute(page: VerifyRoute.page),
    AutoRoute(page: TelegramLoginRoute.page),

    /// Start
    AutoRoute(page: WelcomeRoute.page),
    AutoRoute(page: OnboardingRoute.page),

    /// Main
    AutoRoute(
      page: MainRoute.page,
      children: [
        AutoRoute(page: HomeRoute.page),
        AutoRoute(page: SearchCategoriesRoute.page),
        // The third tab: the booking list (Bronlar), in the slot Shorts held.
        // Registered here AND top-level below — as a tab it is a root with
        // nothing behind it, while Profile's "Bronlarim" tile, the booking
        // pushes and `lumi://my-bookings` still push it as a screen.
        AutoRoute(page: MyBookingsRoute.page),
        // The fourth tab: the Lumi Coin shelf, in the slot `CalendarRoute`
        // held. Registered here AND top-level below — as a tab it is the
        // bare shelf, while a push carries arguments (`topUpFor`,
        // `returnOnPurchase`) that only a caller can supply.
        AutoRoute(page: NewCoinsRoute.page),
        AutoRoute(page: ProfileRoute.page),
        // `MapRoute` is off the bar too: the search tab took its place, and
        // the map is one tap into it (and still the pushed `BranchesMapRoute`).
        // `SearchRoute` (Учреждения) is deliberately absent: the tab is hidden
        // until the centres section is real. The page and its cubit stay put
        // so putting it back is a one-line change here and in `MainPage`.
      ],
    ),

    ///Subscreens

    AutoRoute(page: ClassDetailRoute.page),
    AutoRoute(page: SavedActivitiesRoute.page),
    AutoRoute(page: BranchDetailRoute.page),
    AutoRoute(page: UnclaimedCentreRoute.page),
    AutoRoute(page: BookingRoute.page),
    AutoRoute(page: BookingCompleteRoute.page),
    AutoRoute(page: ProfileDetailRoute.page),
    AutoRoute(page: ChildDetailRoute.page),
    AutoRoute(page: AddChildRoute.page),
    AutoRoute(page: ChangeLanguageRoute.page),
    AutoRoute(page: DocumentsRoute.page),
    AutoRoute(page: SearchDiscoveryRoute.page),
    AutoRoute(page: BranchesMapRoute.page),
    AutoRoute(page: AttendanceHistoryRoute.page),
    AutoRoute(page: AttendanceDetailRoute.page),
    AutoRoute(page: FaqRoute.page),
    AutoRoute(page: BookingDetailRoute.page),
    AutoRoute(page: TicketReceiptRoute.page),
    AutoRoute(page: QrScannerRoute.page),
    AutoRoute(page: CheckinRoute.page),
    AutoRoute(page: FiscalReceiptRoute.page),
    AutoRoute(page: MyBookingsRoute.page),
    // Shorts is off the bar for now; Home's "view as reels" pushes it.
    AutoRoute(page: ShortsRoute.page),
    AutoRoute(page: WalletRoute.page),
    AutoRoute(page: ReferralRoute.page),
    AutoRoute(page: MyCardsRoute.page),
    AutoRoute(page: ClassesGridRoute.page),
    AutoRoute(page: InterestsGridRoute.page),
    AutoRoute(page: AksiyaRoute.page),
    AutoRoute(page: NewCoinsRoute.page),
    AutoRoute(page: ShopRoute.page),
    AutoRoute(page: ShopProductRoute.page),
    AutoRoute(page: FamilyEventsRoute.page),
    AutoRoute(page: FamilyEventRoute.page),
    AutoRoute(page: ShopCheckoutRoute.page),
    AutoRoute(page: ShopDeliveryPointRoute.page),
    AutoRoute(page: ShopOrderRoute.page),
    AutoRoute(page: NotificationsRoute.page),
    AutoRoute(page: ConnectionErrorRoute.page),
  ];
}
