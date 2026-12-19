// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

abstract class _$AppRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    AddChildRoute.name: (routeData) {
      final args = routeData.argsAs<AddChildRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: AddChildPage(
          key: args.key,
          childModel: args.childModel,
          parentId: args.parentId,
        ),
      );
    },
    AksiyaRoute.name: (routeData) {
      final args = routeData.argsAs<AksiyaRouteArgs>(
          orElse: () => const AksiyaRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: AksiyaPage(
          key: args.key,
          slug: args.slug,
        ),
      );
    },
    AttendanceDetailRoute.name: (routeData) {
      final args = routeData.argsAs<AttendanceDetailRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: AttendanceDetailPage(
          key: args.key,
          childModel: args.childModel,
        ),
      );
    },
    AttendanceHistoryRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const AttendanceHistoryPage(),
      );
    },
    BookingCompleteRoute.name: (routeData) {
      final args = routeData.argsAs<BookingCompleteRouteArgs>(
          orElse: () => const BookingCompleteRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: BookingCompletePage(
          key: args.key,
          status: args.status,
          result: args.result,
          lines: args.lines,
          cashbackEarned: args.cashbackEarned,
          walletApplied: args.walletApplied,
          canReturnToActivity: args.canReturnToActivity,
        ),
      );
    },
    BookingDetailRoute.name: (routeData) {
      final args = routeData.argsAs<BookingDetailRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: BookingDetailPage(
          key: args.key,
          orderId: args.orderId,
        ),
      );
    },
    BookingRoute.name: (routeData) {
      final args = routeData.argsAs<BookingRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: BookingPage(
          key: args.key,
          clazz: args.clazz,
          coursePrice: args.coursePrice,
          level: args.level,
          courseOption: args.courseOption,
          ageTiers: args.ageTiers,
        ),
      );
    },
    BranchDetailRoute.name: (routeData) {
      final args = routeData.argsAs<BranchDetailRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: BranchDetailPage(
          key: args.key,
          branch: args.branch,
        ),
      );
    },
    BranchesMapRoute.name: (routeData) {
      final args = routeData.argsAs<BranchesMapRouteArgs>(
          orElse: () => const BranchesMapRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: BranchesMapPage(
          key: args.key,
          branches: args.branches,
          categories: args.categories,
          selectedCategories: args.selectedCategories,
          initialFilter: args.initialFilter,
          initialSearchTerm: args.initialSearchTerm,
          handoff: args.handoff,
        ),
      );
    },
    CalendarRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CalendarPage(),
      );
    },
    ChangeLanguageRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ChangeLanguagePage(),
      );
    },
    CheckinRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<CheckinRouteArgs>(
          orElse: () => CheckinRouteArgs(branchId: pathParams.getString('id')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CheckinPage(
          key: args.key,
          branchId: args.branchId,
        ),
      );
    },
    ChildDetailRoute.name: (routeData) {
      final args = routeData.argsAs<ChildDetailRouteArgs>(
          orElse: () => const ChildDetailRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ChildDetailPage(
          key: args.key,
          child: args.child,
        ),
      );
    },
    ClassDetailRoute.name: (routeData) {
      final args = routeData.argsAs<ClassDetailRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ClassDetailPage(
          key: args.key,
          classModel: args.classModel,
        ),
      );
    },
    ClassesGridRoute.name: (routeData) {
      final args = routeData.argsAs<ClassesGridRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ClassesGridPage(
          key: args.key,
          title: args.title,
          list: args.list,
          initialClasses: args.initialClasses,
        ),
      );
    },
    ConnectionErrorRoute.name: (routeData) {
      return AutoRoutePage<bool>(
        routeData: routeData,
        child: const ConnectionErrorPage(),
      );
    },
    DocumentsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const DocumentsPage(),
      );
    },
    EmptyRouterRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const EmptyRouterPage(),
      );
    },
    FamilyEventRoute.name: (routeData) {
      final args = routeData.argsAs<FamilyEventRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: FamilyEventPage(
          key: args.key,
          events: args.events,
          initialIndex: args.initialIndex,
        ),
      );
    },
    FamilyEventsRoute.name: (routeData) {
      final args = routeData.argsAs<FamilyEventsRouteArgs>(
          orElse: () => const FamilyEventsRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: FamilyEventsPage(
          key: args.key,
          preloaded: args.preloaded,
        ),
      );
    },
    FaqRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const FaqPage(),
      );
    },
    FiscalReceiptRoute.name: (routeData) {
      final args = routeData.argsAs<FiscalReceiptRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: FiscalReceiptPage(
          key: args.key,
          orderId: args.orderId,
          initialUrl: args.initialUrl,
        ),
      );
    },
    HomeRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const HomePage(),
      );
    },
    InterestsGridRoute.name: (routeData) {
      final args = routeData.argsAs<InterestsGridRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: InterestsGridPage(
          key: args.key,
          title: args.title,
        ),
      );
    },
    LoginRoute.name: (routeData) {
      final args = routeData.argsAs<LoginRouteArgs>(
          orElse: () => const LoginRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: LoginPage(key: args.key),
      );
    },
    MainRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MainPage(),
      );
    },
    MapRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MapPage(),
      );
    },
    MyBookingsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MyBookingsPage(),
      );
    },
    MyCardsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MyCardsPage(),
      );
    },
    NewCoinsRoute.name: (routeData) {
      final args = routeData.argsAs<NewCoinsRouteArgs>(
          orElse: () => const NewCoinsRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NewCoinsPage(
          key: args.key,
          topUpFor: args.topUpFor,
          returnOnPurchase: args.returnOnPurchase,
          isIntro: args.isIntro,
        ),
      );
    },
    NotificationsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const NotificationsPage(),
      );
    },
    OnboardingRoute.name: (routeData) {
      final args = routeData.argsAs<OnboardingRouteArgs>(
          orElse: () => const OnboardingRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: OnboardingPage(key: args.key),
      );
    },
    ProfileDetailRoute.name: (routeData) {
      final args = routeData.argsAs<ProfileDetailRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ProfileDetailPage(
          key: args.key,
          user: args.user,
        ),
      );
    },
    ProfileRoute.name: (routeData) {
      final args = routeData.argsAs<ProfileRouteArgs>(
          orElse: () => const ProfileRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ProfilePage(key: args.key),
      );
    },
    QrScannerRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const QrScannerPage(),
      );
    },
    ReferralRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ReferralPage(),
      );
    },
    RegisterRoute.name: (routeData) {
      final args = routeData.argsAs<RegisterRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: RegisterPage(
          key: args.key,
          phoneOrMail: args.phoneOrMail,
        ),
      );
    },
    SavedActivitiesRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SavedActivitiesPage(),
      );
    },
    SearchCategoriesRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SearchCategoriesPage(),
      );
    },
    SearchDiscoveryRoute.name: (routeData) {
      final args = routeData.argsAs<SearchDiscoveryRouteArgs>(
          orElse: () => const SearchDiscoveryRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SearchDiscoveryPage(
          key: args.key,
          initialCategory: args.initialCategory,
          initialKind: args.initialKind,
          autofocusSearch: args.autofocusSearch,
          initialCategories: args.initialCategories,
          initialFilter: args.initialFilter,
          initialSearchTerm: args.initialSearchTerm,
          handoff: args.handoff,
        ),
      );
    },
    SearchRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SearchPage(),
      );
    },
    ShopCheckoutRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ShopCheckoutPage(),
      );
    },
    ShopDeliveryPointRoute.name: (routeData) {
      final args = routeData.argsAs<ShopDeliveryPointRouteArgs>(
          orElse: () => const ShopDeliveryPointRouteArgs());
      return AutoRoutePage<DeliveryPointResult>(
        routeData: routeData,
        child: ShopDeliveryPointPage(
          key: args.key,
          initialLat: args.initialLat,
          initialLng: args.initialLng,
          initialAddress: args.initialAddress,
        ),
      );
    },
    ShopOrderRoute.name: (routeData) {
      final args = routeData.argsAs<ShopOrderRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ShopOrderPage(
          key: args.key,
          orderId: args.orderId,
        ),
      );
    },
    ShopRoute.name: (routeData) {
      final args =
          routeData.argsAs<ShopRouteArgs>(orElse: () => const ShopRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ShopPage(
          key: args.key,
          initialTab: args.initialTab,
          justPaid: args.justPaid,
        ),
      );
    },
    ShopProductRoute.name: (routeData) {
      final args = routeData.argsAs<ShopProductRouteArgs>();
      return AutoRoutePage<bool>(
        routeData: routeData,
        child: ShopProductPage(
          key: args.key,
          productId: args.productId,
          preloaded: args.preloaded,
        ),
      );
    },
    ShortsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ShortsPage(),
      );
    },
    TelegramLoginRoute.name: (routeData) {
      final args = routeData.argsAs<TelegramLoginRouteArgs>(
          orElse: () => const TelegramLoginRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: TelegramLoginPage(key: args.key),
      );
    },
    TicketReceiptRoute.name: (routeData) {
      final args = routeData.argsAs<TicketReceiptRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: TicketReceiptPage(
          key: args.key,
          ticket: args.ticket,
          className: args.className,
          branch: args.branch,
          orderId: args.orderId,
          canCancel: args.canCancel,
          price: args.price,
          paidPrice: args.paidPrice,
          fromPromocode: args.fromPromocode,
        ),
      );
    },
    UnclaimedCentreRoute.name: (routeData) {
      final args = routeData.argsAs<UnclaimedCentreRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: UnclaimedCentrePage(
          key: args.key,
          centre: args.centre,
        ),
      );
    },
    VerifyRoute.name: (routeData) {
      final args = routeData.argsAs<VerifyRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: VerifyPage(
          key: args.key,
          verifyStatus: args.verifyStatus,
          phoneOrEmail: args.phoneOrEmail,
          codeHash: args.codeHash,
          code: args.code,
        ),
      );
    },
    WalletRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const WalletPage(),
      );
    },
    WelcomeRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const WelcomePage(),
      );
    },
  };
}

/// generated route for
/// [AddChildPage]
class AddChildRoute extends PageRouteInfo<AddChildRouteArgs> {
  AddChildRoute({
    Key? key,
    required ChildModel? childModel,
    required String? parentId,
    List<PageRouteInfo>? children,
  }) : super(
          AddChildRoute.name,
          args: AddChildRouteArgs(
            key: key,
            childModel: childModel,
            parentId: parentId,
          ),
          initialChildren: children,
        );

  static const String name = 'AddChildRoute';

  static const PageInfo<AddChildRouteArgs> page =
      PageInfo<AddChildRouteArgs>(name);
}

class AddChildRouteArgs {
  const AddChildRouteArgs({
    this.key,
    required this.childModel,
    required this.parentId,
  });

  final Key? key;

  final ChildModel? childModel;

  final String? parentId;

  @override
  String toString() {
    return 'AddChildRouteArgs{key: $key, childModel: $childModel, parentId: $parentId}';
  }
}

/// generated route for
/// [AksiyaPage]
class AksiyaRoute extends PageRouteInfo<AksiyaRouteArgs> {
  AksiyaRoute({
    Key? key,
    String? slug,
    List<PageRouteInfo>? children,
  }) : super(
          AksiyaRoute.name,
          args: AksiyaRouteArgs(
            key: key,
            slug: slug,
          ),
          initialChildren: children,
        );

  static const String name = 'AksiyaRoute';

  static const PageInfo<AksiyaRouteArgs> page = PageInfo<AksiyaRouteArgs>(name);
}

class AksiyaRouteArgs {
  const AksiyaRouteArgs({
    this.key,
    this.slug,
  });

  final Key? key;

  final String? slug;

  @override
  String toString() {
    return 'AksiyaRouteArgs{key: $key, slug: $slug}';
  }
}

/// generated route for
/// [AttendanceDetailPage]
class AttendanceDetailRoute extends PageRouteInfo<AttendanceDetailRouteArgs> {
  AttendanceDetailRoute({
    Key? key,
    required ChildModel childModel,
    List<PageRouteInfo>? children,
  }) : super(
          AttendanceDetailRoute.name,
          args: AttendanceDetailRouteArgs(
            key: key,
            childModel: childModel,
          ),
          initialChildren: children,
        );

  static const String name = 'AttendanceDetailRoute';

  static const PageInfo<AttendanceDetailRouteArgs> page =
      PageInfo<AttendanceDetailRouteArgs>(name);
}

class AttendanceDetailRouteArgs {
  const AttendanceDetailRouteArgs({
    this.key,
    required this.childModel,
  });

  final Key? key;

  final ChildModel childModel;

  @override
  String toString() {
    return 'AttendanceDetailRouteArgs{key: $key, childModel: $childModel}';
  }
}

/// generated route for
/// [AttendanceHistoryPage]
class AttendanceHistoryRoute extends PageRouteInfo<void> {
  const AttendanceHistoryRoute({List<PageRouteInfo>? children})
      : super(
          AttendanceHistoryRoute.name,
          initialChildren: children,
        );

  static const String name = 'AttendanceHistoryRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [BookingCompletePage]
class BookingCompleteRoute extends PageRouteInfo<BookingCompleteRouteArgs> {
  BookingCompleteRoute({
    Key? key,
    BookingResultStatus status = BookingResultStatus.paid,
    CheckoutResult? result,
    List<OrderLine> lines = const [],
    num cashbackEarned = 0,
    num walletApplied = 0,
    bool canReturnToActivity = false,
    List<PageRouteInfo>? children,
  }) : super(
          BookingCompleteRoute.name,
          args: BookingCompleteRouteArgs(
            key: key,
            status: status,
            result: result,
            lines: lines,
            cashbackEarned: cashbackEarned,
            walletApplied: walletApplied,
            canReturnToActivity: canReturnToActivity,
          ),
          initialChildren: children,
        );

  static const String name = 'BookingCompleteRoute';

  static const PageInfo<BookingCompleteRouteArgs> page =
      PageInfo<BookingCompleteRouteArgs>(name);
}

class BookingCompleteRouteArgs {
  const BookingCompleteRouteArgs({
    this.key,
    this.status = BookingResultStatus.paid,
    this.result,
    this.lines = const [],
    this.cashbackEarned = 0,
    this.walletApplied = 0,
    this.canReturnToActivity = false,
  });

  final Key? key;

  final BookingResultStatus status;

  final CheckoutResult? result;

  final List<OrderLine> lines;

  final num cashbackEarned;

  final num walletApplied;

  final bool canReturnToActivity;

  @override
  String toString() {
    return 'BookingCompleteRouteArgs{key: $key, status: $status, result: $result, lines: $lines, cashbackEarned: $cashbackEarned, walletApplied: $walletApplied, canReturnToActivity: $canReturnToActivity}';
  }
}

/// generated route for
/// [BookingDetailPage]
class BookingDetailRoute extends PageRouteInfo<BookingDetailRouteArgs> {
  BookingDetailRoute({
    Key? key,
    required String orderId,
    List<PageRouteInfo>? children,
  }) : super(
          BookingDetailRoute.name,
          args: BookingDetailRouteArgs(
            key: key,
            orderId: orderId,
          ),
          initialChildren: children,
        );

  static const String name = 'BookingDetailRoute';

  static const PageInfo<BookingDetailRouteArgs> page =
      PageInfo<BookingDetailRouteArgs>(name);
}

class BookingDetailRouteArgs {
  const BookingDetailRouteArgs({
    this.key,
    required this.orderId,
  });

  final Key? key;

  final String orderId;

  @override
  String toString() {
    return 'BookingDetailRouteArgs{key: $key, orderId: $orderId}';
  }
}

/// generated route for
/// [BookingPage]
class BookingRoute extends PageRouteInfo<BookingRouteArgs> {
  BookingRoute({
    Key? key,
    required ClassFullModel clazz,
    num? coursePrice,
    CourseLevel? level,
    CoursePurchaseOption? courseOption,
    List<CourseAgeTier> ageTiers = const [],
    List<PageRouteInfo>? children,
  }) : super(
          BookingRoute.name,
          args: BookingRouteArgs(
            key: key,
            clazz: clazz,
            coursePrice: coursePrice,
            level: level,
            courseOption: courseOption,
            ageTiers: ageTiers,
          ),
          initialChildren: children,
        );

  static const String name = 'BookingRoute';

  static const PageInfo<BookingRouteArgs> page =
      PageInfo<BookingRouteArgs>(name);
}

class BookingRouteArgs {
  const BookingRouteArgs({
    this.key,
    required this.clazz,
    this.coursePrice,
    this.level,
    this.courseOption,
    this.ageTiers = const [],
  });

  final Key? key;

  final ClassFullModel clazz;

  final num? coursePrice;

  final CourseLevel? level;

  final CoursePurchaseOption? courseOption;

  final List<CourseAgeTier> ageTiers;

  @override
  String toString() {
    return 'BookingRouteArgs{key: $key, clazz: $clazz, coursePrice: $coursePrice, level: $level, courseOption: $courseOption, ageTiers: $ageTiers}';
  }
}

/// generated route for
/// [BranchDetailPage]
class BranchDetailRoute extends PageRouteInfo<BranchDetailRouteArgs> {
  BranchDetailRoute({
    Key? key,
    required HomBranch branch,
    List<PageRouteInfo>? children,
  }) : super(
          BranchDetailRoute.name,
          args: BranchDetailRouteArgs(
            key: key,
            branch: branch,
          ),
          initialChildren: children,
        );

  static const String name = 'BranchDetailRoute';

  static const PageInfo<BranchDetailRouteArgs> page =
      PageInfo<BranchDetailRouteArgs>(name);
}

class BranchDetailRouteArgs {
  const BranchDetailRouteArgs({
    this.key,
    required this.branch,
  });

  final Key? key;

  final HomBranch branch;

  @override
  String toString() {
    return 'BranchDetailRouteArgs{key: $key, branch: $branch}';
  }
}

/// generated route for
/// [BranchesMapPage]
class BranchesMapRoute extends PageRouteInfo<BranchesMapRouteArgs> {
  BranchesMapRoute({
    Key? key,
    List<HomBranch> branches = const [],
    List<HomCategory> categories = const [],
    List<HomCategory> selectedCategories = const [],
    FilterResult? initialFilter,
    String initialSearchTerm = '',
    SearchHandoff? handoff,
    List<PageRouteInfo>? children,
  }) : super(
          BranchesMapRoute.name,
          args: BranchesMapRouteArgs(
            key: key,
            branches: branches,
            categories: categories,
            selectedCategories: selectedCategories,
            initialFilter: initialFilter,
            initialSearchTerm: initialSearchTerm,
            handoff: handoff,
          ),
          initialChildren: children,
        );

  static const String name = 'BranchesMapRoute';

  static const PageInfo<BranchesMapRouteArgs> page =
      PageInfo<BranchesMapRouteArgs>(name);
}

class BranchesMapRouteArgs {
  const BranchesMapRouteArgs({
    this.key,
    this.branches = const [],
    this.categories = const [],
    this.selectedCategories = const [],
    this.initialFilter,
    this.initialSearchTerm = '',
    this.handoff,
  });

  final Key? key;

  final List<HomBranch> branches;

  final List<HomCategory> categories;

  final List<HomCategory> selectedCategories;

  final FilterResult? initialFilter;

  final String initialSearchTerm;

  final SearchHandoff? handoff;

  @override
  String toString() {
    return 'BranchesMapRouteArgs{key: $key, branches: $branches, categories: $categories, selectedCategories: $selectedCategories, initialFilter: $initialFilter, initialSearchTerm: $initialSearchTerm, handoff: $handoff}';
  }
}

/// generated route for
/// [CalendarPage]
class CalendarRoute extends PageRouteInfo<void> {
  const CalendarRoute({List<PageRouteInfo>? children})
      : super(
          CalendarRoute.name,
          initialChildren: children,
        );

  static const String name = 'CalendarRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ChangeLanguagePage]
class ChangeLanguageRoute extends PageRouteInfo<void> {
  const ChangeLanguageRoute({List<PageRouteInfo>? children})
      : super(
          ChangeLanguageRoute.name,
          initialChildren: children,
        );

  static const String name = 'ChangeLanguageRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [CheckinPage]
class CheckinRoute extends PageRouteInfo<CheckinRouteArgs> {
  CheckinRoute({
    Key? key,
    required String branchId,
    List<PageRouteInfo>? children,
  }) : super(
          CheckinRoute.name,
          args: CheckinRouteArgs(
            key: key,
            branchId: branchId,
          ),
          rawPathParams: {'id': branchId},
          initialChildren: children,
        );

  static const String name = 'CheckinRoute';

  static const PageInfo<CheckinRouteArgs> page =
      PageInfo<CheckinRouteArgs>(name);
}

class CheckinRouteArgs {
  const CheckinRouteArgs({
    this.key,
    required this.branchId,
  });

  final Key? key;

  final String branchId;

  @override
  String toString() {
    return 'CheckinRouteArgs{key: $key, branchId: $branchId}';
  }
}

/// generated route for
/// [ChildDetailPage]
class ChildDetailRoute extends PageRouteInfo<ChildDetailRouteArgs> {
  ChildDetailRoute({
    Key? key,
    ChildModel? child,
    List<PageRouteInfo>? children,
  }) : super(
          ChildDetailRoute.name,
          args: ChildDetailRouteArgs(
            key: key,
            child: child,
          ),
          initialChildren: children,
        );

  static const String name = 'ChildDetailRoute';

  static const PageInfo<ChildDetailRouteArgs> page =
      PageInfo<ChildDetailRouteArgs>(name);
}

class ChildDetailRouteArgs {
  const ChildDetailRouteArgs({
    this.key,
    this.child,
  });

  final Key? key;

  final ChildModel? child;

  @override
  String toString() {
    return 'ChildDetailRouteArgs{key: $key, child: $child}';
  }
}

/// generated route for
/// [ClassDetailPage]
class ClassDetailRoute extends PageRouteInfo<ClassDetailRouteArgs> {
  ClassDetailRoute({
    Key? key,
    required HomClass classModel,
    List<PageRouteInfo>? children,
  }) : super(
          ClassDetailRoute.name,
          args: ClassDetailRouteArgs(
            key: key,
            classModel: classModel,
          ),
          initialChildren: children,
        );

  static const String name = 'ClassDetailRoute';

  static const PageInfo<ClassDetailRouteArgs> page =
      PageInfo<ClassDetailRouteArgs>(name);
}

class ClassDetailRouteArgs {
  const ClassDetailRouteArgs({
    this.key,
    required this.classModel,
  });

  final Key? key;

  final HomClass classModel;

  @override
  String toString() {
    return 'ClassDetailRouteArgs{key: $key, classModel: $classModel}';
  }
}

/// generated route for
/// [ClassesGridPage]
class ClassesGridRoute extends PageRouteInfo<ClassesGridRouteArgs> {
  ClassesGridRoute({
    Key? key,
    required String title,
    required HomeClassList list,
    List<HomClass> initialClasses = const [],
    List<PageRouteInfo>? children,
  }) : super(
          ClassesGridRoute.name,
          args: ClassesGridRouteArgs(
            key: key,
            title: title,
            list: list,
            initialClasses: initialClasses,
          ),
          initialChildren: children,
        );

  static const String name = 'ClassesGridRoute';

  static const PageInfo<ClassesGridRouteArgs> page =
      PageInfo<ClassesGridRouteArgs>(name);
}

class ClassesGridRouteArgs {
  const ClassesGridRouteArgs({
    this.key,
    required this.title,
    required this.list,
    this.initialClasses = const [],
  });

  final Key? key;

  final String title;

  final HomeClassList list;

  final List<HomClass> initialClasses;

  @override
  String toString() {
    return 'ClassesGridRouteArgs{key: $key, title: $title, list: $list, initialClasses: $initialClasses}';
  }
}

/// generated route for
/// [ConnectionErrorPage]
class ConnectionErrorRoute extends PageRouteInfo<void> {
  const ConnectionErrorRoute({List<PageRouteInfo>? children})
      : super(
          ConnectionErrorRoute.name,
          initialChildren: children,
        );

  static const String name = 'ConnectionErrorRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [DocumentsPage]
class DocumentsRoute extends PageRouteInfo<void> {
  const DocumentsRoute({List<PageRouteInfo>? children})
      : super(
          DocumentsRoute.name,
          initialChildren: children,
        );

  static const String name = 'DocumentsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [EmptyRouterPage]
class EmptyRouterRoute extends PageRouteInfo<void> {
  const EmptyRouterRoute({List<PageRouteInfo>? children})
      : super(
          EmptyRouterRoute.name,
          initialChildren: children,
        );

  static const String name = 'EmptyRouterRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [FamilyEventPage]
class FamilyEventRoute extends PageRouteInfo<FamilyEventRouteArgs> {
  FamilyEventRoute({
    Key? key,
    required List<FamilyEvent> events,
    int initialIndex = 0,
    List<PageRouteInfo>? children,
  }) : super(
          FamilyEventRoute.name,
          args: FamilyEventRouteArgs(
            key: key,
            events: events,
            initialIndex: initialIndex,
          ),
          initialChildren: children,
        );

  static const String name = 'FamilyEventRoute';

  static const PageInfo<FamilyEventRouteArgs> page =
      PageInfo<FamilyEventRouteArgs>(name);
}

class FamilyEventRouteArgs {
  const FamilyEventRouteArgs({
    this.key,
    required this.events,
    this.initialIndex = 0,
  });

  final Key? key;

  final List<FamilyEvent> events;

  final int initialIndex;

  @override
  String toString() {
    return 'FamilyEventRouteArgs{key: $key, events: $events, initialIndex: $initialIndex}';
  }
}

/// generated route for
/// [FamilyEventsPage]
class FamilyEventsRoute extends PageRouteInfo<FamilyEventsRouteArgs> {
  FamilyEventsRoute({
    Key? key,
    List<FamilyEvent>? preloaded,
    List<PageRouteInfo>? children,
  }) : super(
          FamilyEventsRoute.name,
          args: FamilyEventsRouteArgs(
            key: key,
            preloaded: preloaded,
          ),
          initialChildren: children,
        );

  static const String name = 'FamilyEventsRoute';

  static const PageInfo<FamilyEventsRouteArgs> page =
      PageInfo<FamilyEventsRouteArgs>(name);
}

class FamilyEventsRouteArgs {
  const FamilyEventsRouteArgs({
    this.key,
    this.preloaded,
  });

  final Key? key;

  final List<FamilyEvent>? preloaded;

  @override
  String toString() {
    return 'FamilyEventsRouteArgs{key: $key, preloaded: $preloaded}';
  }
}

/// generated route for
/// [FaqPage]
class FaqRoute extends PageRouteInfo<void> {
  const FaqRoute({List<PageRouteInfo>? children})
      : super(
          FaqRoute.name,
          initialChildren: children,
        );

  static const String name = 'FaqRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [FiscalReceiptPage]
class FiscalReceiptRoute extends PageRouteInfo<FiscalReceiptRouteArgs> {
  FiscalReceiptRoute({
    Key? key,
    required String orderId,
    String? initialUrl,
    List<PageRouteInfo>? children,
  }) : super(
          FiscalReceiptRoute.name,
          args: FiscalReceiptRouteArgs(
            key: key,
            orderId: orderId,
            initialUrl: initialUrl,
          ),
          initialChildren: children,
        );

  static const String name = 'FiscalReceiptRoute';

  static const PageInfo<FiscalReceiptRouteArgs> page =
      PageInfo<FiscalReceiptRouteArgs>(name);
}

class FiscalReceiptRouteArgs {
  const FiscalReceiptRouteArgs({
    this.key,
    required this.orderId,
    this.initialUrl,
  });

  final Key? key;

  final String orderId;

  final String? initialUrl;

  @override
  String toString() {
    return 'FiscalReceiptRouteArgs{key: $key, orderId: $orderId, initialUrl: $initialUrl}';
  }
}

/// generated route for
/// [HomePage]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [InterestsGridPage]
class InterestsGridRoute extends PageRouteInfo<InterestsGridRouteArgs> {
  InterestsGridRoute({
    Key? key,
    required String title,
    List<PageRouteInfo>? children,
  }) : super(
          InterestsGridRoute.name,
          args: InterestsGridRouteArgs(
            key: key,
            title: title,
          ),
          initialChildren: children,
        );

  static const String name = 'InterestsGridRoute';

  static const PageInfo<InterestsGridRouteArgs> page =
      PageInfo<InterestsGridRouteArgs>(name);
}

class InterestsGridRouteArgs {
  const InterestsGridRouteArgs({
    this.key,
    required this.title,
  });

  final Key? key;

  final String title;

  @override
  String toString() {
    return 'InterestsGridRouteArgs{key: $key, title: $title}';
  }
}

/// generated route for
/// [LoginPage]
class LoginRoute extends PageRouteInfo<LoginRouteArgs> {
  LoginRoute({
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          LoginRoute.name,
          args: LoginRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const PageInfo<LoginRouteArgs> page = PageInfo<LoginRouteArgs>(name);
}

class LoginRouteArgs {
  const LoginRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'LoginRouteArgs{key: $key}';
  }
}

/// generated route for
/// [MainPage]
class MainRoute extends PageRouteInfo<void> {
  const MainRoute({List<PageRouteInfo>? children})
      : super(
          MainRoute.name,
          initialChildren: children,
        );

  static const String name = 'MainRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [MapPage]
class MapRoute extends PageRouteInfo<void> {
  const MapRoute({List<PageRouteInfo>? children})
      : super(
          MapRoute.name,
          initialChildren: children,
        );

  static const String name = 'MapRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [MyBookingsPage]
class MyBookingsRoute extends PageRouteInfo<void> {
  const MyBookingsRoute({List<PageRouteInfo>? children})
      : super(
          MyBookingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'MyBookingsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [MyCardsPage]
class MyCardsRoute extends PageRouteInfo<void> {
  const MyCardsRoute({List<PageRouteInfo>? children})
      : super(
          MyCardsRoute.name,
          initialChildren: children,
        );

  static const String name = 'MyCardsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [NewCoinsPage]
class NewCoinsRoute extends PageRouteInfo<NewCoinsRouteArgs> {
  NewCoinsRoute({
    Key? key,
    int? topUpFor,
    bool returnOnPurchase = false,
    bool isIntro = false,
    List<PageRouteInfo>? children,
  }) : super(
          NewCoinsRoute.name,
          args: NewCoinsRouteArgs(
            key: key,
            topUpFor: topUpFor,
            returnOnPurchase: returnOnPurchase,
            isIntro: isIntro,
          ),
          initialChildren: children,
        );

  static const String name = 'NewCoinsRoute';

  static const PageInfo<NewCoinsRouteArgs> page =
      PageInfo<NewCoinsRouteArgs>(name);
}

class NewCoinsRouteArgs {
  const NewCoinsRouteArgs({
    this.key,
    this.topUpFor,
    this.returnOnPurchase = false,
    this.isIntro = false,
  });

  final Key? key;

  final int? topUpFor;

  final bool returnOnPurchase;

  final bool isIntro;

  @override
  String toString() {
    return 'NewCoinsRouteArgs{key: $key, topUpFor: $topUpFor, returnOnPurchase: $returnOnPurchase, isIntro: $isIntro}';
  }
}

/// generated route for
/// [NotificationsPage]
class NotificationsRoute extends PageRouteInfo<void> {
  const NotificationsRoute({List<PageRouteInfo>? children})
      : super(
          NotificationsRoute.name,
          initialChildren: children,
        );

  static const String name = 'NotificationsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [OnboardingPage]
class OnboardingRoute extends PageRouteInfo<OnboardingRouteArgs> {
  OnboardingRoute({
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          OnboardingRoute.name,
          args: OnboardingRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'OnboardingRoute';

  static const PageInfo<OnboardingRouteArgs> page =
      PageInfo<OnboardingRouteArgs>(name);
}

class OnboardingRouteArgs {
  const OnboardingRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'OnboardingRouteArgs{key: $key}';
  }
}

/// generated route for
/// [ProfileDetailPage]
class ProfileDetailRoute extends PageRouteInfo<ProfileDetailRouteArgs> {
  ProfileDetailRoute({
    Key? key,
    required HomForUser user,
    List<PageRouteInfo>? children,
  }) : super(
          ProfileDetailRoute.name,
          args: ProfileDetailRouteArgs(
            key: key,
            user: user,
          ),
          initialChildren: children,
        );

  static const String name = 'ProfileDetailRoute';

  static const PageInfo<ProfileDetailRouteArgs> page =
      PageInfo<ProfileDetailRouteArgs>(name);
}

class ProfileDetailRouteArgs {
  const ProfileDetailRouteArgs({
    this.key,
    required this.user,
  });

  final Key? key;

  final HomForUser user;

  @override
  String toString() {
    return 'ProfileDetailRouteArgs{key: $key, user: $user}';
  }
}

/// generated route for
/// [ProfilePage]
class ProfileRoute extends PageRouteInfo<ProfileRouteArgs> {
  ProfileRoute({
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          ProfileRoute.name,
          args: ProfileRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'ProfileRoute';

  static const PageInfo<ProfileRouteArgs> page =
      PageInfo<ProfileRouteArgs>(name);
}

class ProfileRouteArgs {
  const ProfileRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'ProfileRouteArgs{key: $key}';
  }
}

/// generated route for
/// [QrScannerPage]
class QrScannerRoute extends PageRouteInfo<void> {
  const QrScannerRoute({List<PageRouteInfo>? children})
      : super(
          QrScannerRoute.name,
          initialChildren: children,
        );

  static const String name = 'QrScannerRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ReferralPage]
class ReferralRoute extends PageRouteInfo<void> {
  const ReferralRoute({List<PageRouteInfo>? children})
      : super(
          ReferralRoute.name,
          initialChildren: children,
        );

  static const String name = 'ReferralRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RegisterPage]
class RegisterRoute extends PageRouteInfo<RegisterRouteArgs> {
  RegisterRoute({
    Key? key,
    required String phoneOrMail,
    List<PageRouteInfo>? children,
  }) : super(
          RegisterRoute.name,
          args: RegisterRouteArgs(
            key: key,
            phoneOrMail: phoneOrMail,
          ),
          initialChildren: children,
        );

  static const String name = 'RegisterRoute';

  static const PageInfo<RegisterRouteArgs> page =
      PageInfo<RegisterRouteArgs>(name);
}

class RegisterRouteArgs {
  const RegisterRouteArgs({
    this.key,
    required this.phoneOrMail,
  });

  final Key? key;

  final String phoneOrMail;

  @override
  String toString() {
    return 'RegisterRouteArgs{key: $key, phoneOrMail: $phoneOrMail}';
  }
}

/// generated route for
/// [SavedActivitiesPage]
class SavedActivitiesRoute extends PageRouteInfo<void> {
  const SavedActivitiesRoute({List<PageRouteInfo>? children})
      : super(
          SavedActivitiesRoute.name,
          initialChildren: children,
        );

  static const String name = 'SavedActivitiesRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SearchCategoriesPage]
class SearchCategoriesRoute extends PageRouteInfo<void> {
  const SearchCategoriesRoute({List<PageRouteInfo>? children})
      : super(
          SearchCategoriesRoute.name,
          initialChildren: children,
        );

  static const String name = 'SearchCategoriesRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SearchDiscoveryPage]
class SearchDiscoveryRoute extends PageRouteInfo<SearchDiscoveryRouteArgs> {
  SearchDiscoveryRoute({
    Key? key,
    HomCategory? initialCategory,
    ActivityKind initialKind = ActivityKind.any,
    bool autofocusSearch = false,
    List<HomCategory> initialCategories = const [],
    FilterResult? initialFilter,
    String initialSearchTerm = '',
    SearchHandoff? handoff,
    List<PageRouteInfo>? children,
  }) : super(
          SearchDiscoveryRoute.name,
          args: SearchDiscoveryRouteArgs(
            key: key,
            initialCategory: initialCategory,
            initialKind: initialKind,
            autofocusSearch: autofocusSearch,
            initialCategories: initialCategories,
            initialFilter: initialFilter,
            initialSearchTerm: initialSearchTerm,
            handoff: handoff,
          ),
          initialChildren: children,
        );

  static const String name = 'SearchDiscoveryRoute';

  static const PageInfo<SearchDiscoveryRouteArgs> page =
      PageInfo<SearchDiscoveryRouteArgs>(name);
}

class SearchDiscoveryRouteArgs {
  const SearchDiscoveryRouteArgs({
    this.key,
    this.initialCategory,
    this.initialKind = ActivityKind.any,
    this.autofocusSearch = false,
    this.initialCategories = const [],
    this.initialFilter,
    this.initialSearchTerm = '',
    this.handoff,
  });

  final Key? key;

  final HomCategory? initialCategory;

  final ActivityKind initialKind;

  final bool autofocusSearch;

  final List<HomCategory> initialCategories;

  final FilterResult? initialFilter;

  final String initialSearchTerm;

  final SearchHandoff? handoff;

  @override
  String toString() {
    return 'SearchDiscoveryRouteArgs{key: $key, initialCategory: $initialCategory, initialKind: $initialKind, autofocusSearch: $autofocusSearch, initialCategories: $initialCategories, initialFilter: $initialFilter, initialSearchTerm: $initialSearchTerm, handoff: $handoff}';
  }
}

/// generated route for
/// [SearchPage]
class SearchRoute extends PageRouteInfo<void> {
  const SearchRoute({List<PageRouteInfo>? children})
      : super(
          SearchRoute.name,
          initialChildren: children,
        );

  static const String name = 'SearchRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ShopCheckoutPage]
class ShopCheckoutRoute extends PageRouteInfo<void> {
  const ShopCheckoutRoute({List<PageRouteInfo>? children})
      : super(
          ShopCheckoutRoute.name,
          initialChildren: children,
        );

  static const String name = 'ShopCheckoutRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ShopDeliveryPointPage]
class ShopDeliveryPointRoute extends PageRouteInfo<ShopDeliveryPointRouteArgs> {
  ShopDeliveryPointRoute({
    Key? key,
    double? initialLat,
    double? initialLng,
    String? initialAddress,
    List<PageRouteInfo>? children,
  }) : super(
          ShopDeliveryPointRoute.name,
          args: ShopDeliveryPointRouteArgs(
            key: key,
            initialLat: initialLat,
            initialLng: initialLng,
            initialAddress: initialAddress,
          ),
          initialChildren: children,
        );

  static const String name = 'ShopDeliveryPointRoute';

  static const PageInfo<ShopDeliveryPointRouteArgs> page =
      PageInfo<ShopDeliveryPointRouteArgs>(name);
}

class ShopDeliveryPointRouteArgs {
  const ShopDeliveryPointRouteArgs({
    this.key,
    this.initialLat,
    this.initialLng,
    this.initialAddress,
  });

  final Key? key;

  final double? initialLat;

  final double? initialLng;

  final String? initialAddress;

  @override
  String toString() {
    return 'ShopDeliveryPointRouteArgs{key: $key, initialLat: $initialLat, initialLng: $initialLng, initialAddress: $initialAddress}';
  }
}

/// generated route for
/// [ShopOrderPage]
class ShopOrderRoute extends PageRouteInfo<ShopOrderRouteArgs> {
  ShopOrderRoute({
    Key? key,
    required String orderId,
    List<PageRouteInfo>? children,
  }) : super(
          ShopOrderRoute.name,
          args: ShopOrderRouteArgs(
            key: key,
            orderId: orderId,
          ),
          initialChildren: children,
        );

  static const String name = 'ShopOrderRoute';

  static const PageInfo<ShopOrderRouteArgs> page =
      PageInfo<ShopOrderRouteArgs>(name);
}

class ShopOrderRouteArgs {
  const ShopOrderRouteArgs({
    this.key,
    required this.orderId,
  });

  final Key? key;

  final String orderId;

  @override
  String toString() {
    return 'ShopOrderRouteArgs{key: $key, orderId: $orderId}';
  }
}

/// generated route for
/// [ShopPage]
class ShopRoute extends PageRouteInfo<ShopRouteArgs> {
  ShopRoute({
    Key? key,
    int initialTab = 0,
    bool justPaid = false,
    List<PageRouteInfo>? children,
  }) : super(
          ShopRoute.name,
          args: ShopRouteArgs(
            key: key,
            initialTab: initialTab,
            justPaid: justPaid,
          ),
          initialChildren: children,
        );

  static const String name = 'ShopRoute';

  static const PageInfo<ShopRouteArgs> page = PageInfo<ShopRouteArgs>(name);
}

class ShopRouteArgs {
  const ShopRouteArgs({
    this.key,
    this.initialTab = 0,
    this.justPaid = false,
  });

  final Key? key;

  final int initialTab;

  final bool justPaid;

  @override
  String toString() {
    return 'ShopRouteArgs{key: $key, initialTab: $initialTab, justPaid: $justPaid}';
  }
}

/// generated route for
/// [ShopProductPage]
class ShopProductRoute extends PageRouteInfo<ShopProductRouteArgs> {
  ShopProductRoute({
    Key? key,
    required String productId,
    ShopProduct? preloaded,
    List<PageRouteInfo>? children,
  }) : super(
          ShopProductRoute.name,
          args: ShopProductRouteArgs(
            key: key,
            productId: productId,
            preloaded: preloaded,
          ),
          initialChildren: children,
        );

  static const String name = 'ShopProductRoute';

  static const PageInfo<ShopProductRouteArgs> page =
      PageInfo<ShopProductRouteArgs>(name);
}

class ShopProductRouteArgs {
  const ShopProductRouteArgs({
    this.key,
    required this.productId,
    this.preloaded,
  });

  final Key? key;

  final String productId;

  final ShopProduct? preloaded;

  @override
  String toString() {
    return 'ShopProductRouteArgs{key: $key, productId: $productId, preloaded: $preloaded}';
  }
}

/// generated route for
/// [ShortsPage]
class ShortsRoute extends PageRouteInfo<void> {
  const ShortsRoute({List<PageRouteInfo>? children})
      : super(
          ShortsRoute.name,
          initialChildren: children,
        );

  static const String name = 'ShortsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [TelegramLoginPage]
class TelegramLoginRoute extends PageRouteInfo<TelegramLoginRouteArgs> {
  TelegramLoginRoute({
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          TelegramLoginRoute.name,
          args: TelegramLoginRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'TelegramLoginRoute';

  static const PageInfo<TelegramLoginRouteArgs> page =
      PageInfo<TelegramLoginRouteArgs>(name);
}

class TelegramLoginRouteArgs {
  const TelegramLoginRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'TelegramLoginRouteArgs{key: $key}';
  }
}

/// generated route for
/// [TicketReceiptPage]
class TicketReceiptRoute extends PageRouteInfo<TicketReceiptRouteArgs> {
  TicketReceiptRoute({
    Key? key,
    required OrderTicket ticket,
    String? className,
    String? branch,
    String? orderId,
    bool canCancel = false,
    num? price,
    num? paidPrice,
    bool fromPromocode = false,
    List<PageRouteInfo>? children,
  }) : super(
          TicketReceiptRoute.name,
          args: TicketReceiptRouteArgs(
            key: key,
            ticket: ticket,
            className: className,
            branch: branch,
            orderId: orderId,
            canCancel: canCancel,
            price: price,
            paidPrice: paidPrice,
            fromPromocode: fromPromocode,
          ),
          initialChildren: children,
        );

  static const String name = 'TicketReceiptRoute';

  static const PageInfo<TicketReceiptRouteArgs> page =
      PageInfo<TicketReceiptRouteArgs>(name);
}

class TicketReceiptRouteArgs {
  const TicketReceiptRouteArgs({
    this.key,
    required this.ticket,
    this.className,
    this.branch,
    this.orderId,
    this.canCancel = false,
    this.price,
    this.paidPrice,
    this.fromPromocode = false,
  });

  final Key? key;

  final OrderTicket ticket;

  final String? className;

  final String? branch;

  final String? orderId;

  final bool canCancel;

  final num? price;

  final num? paidPrice;

  final bool fromPromocode;

  @override
  String toString() {
    return 'TicketReceiptRouteArgs{key: $key, ticket: $ticket, className: $className, branch: $branch, orderId: $orderId, canCancel: $canCancel, price: $price, paidPrice: $paidPrice, fromPromocode: $fromPromocode}';
  }
}

/// generated route for
/// [UnclaimedCentrePage]
class UnclaimedCentreRoute extends PageRouteInfo<UnclaimedCentreRouteArgs> {
  UnclaimedCentreRoute({
    Key? key,
    required UnclaimedCentre centre,
    List<PageRouteInfo>? children,
  }) : super(
          UnclaimedCentreRoute.name,
          args: UnclaimedCentreRouteArgs(
            key: key,
            centre: centre,
          ),
          initialChildren: children,
        );

  static const String name = 'UnclaimedCentreRoute';

  static const PageInfo<UnclaimedCentreRouteArgs> page =
      PageInfo<UnclaimedCentreRouteArgs>(name);
}

class UnclaimedCentreRouteArgs {
  const UnclaimedCentreRouteArgs({
    this.key,
    required this.centre,
  });

  final Key? key;

  final UnclaimedCentre centre;

  @override
  String toString() {
    return 'UnclaimedCentreRouteArgs{key: $key, centre: $centre}';
  }
}

/// generated route for
/// [VerifyPage]
class VerifyRoute extends PageRouteInfo<VerifyRouteArgs> {
  VerifyRoute({
    Key? key,
    required VerifyStatus verifyStatus,
    required String phoneOrEmail,
    String? codeHash,
    int? code,
    List<PageRouteInfo>? children,
  }) : super(
          VerifyRoute.name,
          args: VerifyRouteArgs(
            key: key,
            verifyStatus: verifyStatus,
            phoneOrEmail: phoneOrEmail,
            codeHash: codeHash,
            code: code,
          ),
          initialChildren: children,
        );

  static const String name = 'VerifyRoute';

  static const PageInfo<VerifyRouteArgs> page = PageInfo<VerifyRouteArgs>(name);
}

class VerifyRouteArgs {
  const VerifyRouteArgs({
    this.key,
    required this.verifyStatus,
    required this.phoneOrEmail,
    this.codeHash,
    this.code,
  });

  final Key? key;

  final VerifyStatus verifyStatus;

  final String phoneOrEmail;

  final String? codeHash;

  final int? code;

  @override
  String toString() {
    return 'VerifyRouteArgs{key: $key, verifyStatus: $verifyStatus, phoneOrEmail: $phoneOrEmail, codeHash: $codeHash, code: $code}';
  }
}

/// generated route for
/// [WalletPage]
class WalletRoute extends PageRouteInfo<void> {
  const WalletRoute({List<PageRouteInfo>? children})
      : super(
          WalletRoute.name,
          initialChildren: children,
        );

  static const String name = 'WalletRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [WelcomePage]
class WelcomeRoute extends PageRouteInfo<void> {
  const WelcomeRoute({List<PageRouteInfo>? children})
      : super(
          WelcomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'WelcomeRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}
