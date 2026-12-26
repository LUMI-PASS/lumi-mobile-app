import 'package:lumi_pass/data/api_model/activity_sale/activity_sale.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumi_pass/data/api_model/socials/centre_socials.dart';
import 'package:lumi_pass/data/api_model/home_model/course_price_kind.dart';
import 'package:lumi_pass/data/api_model/interest_topic/interest_topic.dart';

part 'home_model.freezed.dart';

part 'home_model.g.dart';

@freezed
class HomeModel with _$HomeModel {
  const factory HomeModel({
    bool? success,
    HomData? data,
  }) = _HomeModel;

  factory HomeModel.fromJson(Map<String, dynamic> json) =>
      _$HomeModelFromJson(json);
}

@freezed
class HomData with _$HomData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomData({
    HomForUser? forUser,
    HomUpcomingClass? upcomingClass,
    List<HomBanner>? banners,
    HomCategoryPage? categories,
    HomClassPage? newClasses,
    HomNearClasses? nearClasses,
    // Courses — their own home row. The backend keeps them OUT of
    // newClasses/nearClasses, because a course is bought as a trial or as the
    // whole course, not per session.
    HomClassPage? courses,

    /// What suits this parent's children, picked from the topics chosen for
    /// each of them — activities and courses together. Present only when
    /// there is a child with topics picked and something matched; absent on a
    /// server that predates it. Home draws it in place of [courses].
    HomClassPage? forChildren,

    /// Whether anyone in the family has picked a topic yet. Most accounts
    /// predate the question, and home asks them while this is false. Null for
    /// a signed-out viewer, and on a server that predates the field.
    bool? interestsPicked,
  }) = _HomData;

  factory HomData.fromJson(Map<String, dynamic> json) =>
      _$HomDataFromJson(json);
}

@freezed
class HomForUser with _$HomForUser {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomForUser({
    String? id,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? dob,
    String? gender,
    String? type,
    String? city,
    String? district,

    /// Ids of the topics the parent picked for themselves — "what are you
    /// looking for?". Null from a server that predates the question.
    List<String>? interests,
    bool? isVerified,
    String? createdAt,
    String? updatedAt,
  }) = _HomForUser;

  factory HomForUser.fromJson(Map<String, dynamic> json) =>
      _$HomForUserFromJson(json);
}

@freezed
class HomBanner with _$HomBanner {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomBanner({
    String? id,
    String? title,
    String? description,
    String? url,
    String? image,

    /// Where the banner goes when tapped, as configured in the adminka.
    ///
    /// `lumi://…` and our own `https://…/share/…` links open a screen in the
    /// app; any other `http(s)` URL opens the browser; null or empty means the
    /// banner is not tappable. Resolved by `AppLinkOpener`.
    String? link,
    String? createdAt,
    String? updatedAt,
  }) = _HomBanner;

  factory HomBanner.fromJson(Map<String, dynamic> json) =>
      _$HomBannerFromJson(json);
}

extension HomBannerX on HomBanner {
  /// Whether this banner should be tappable at all. The backend sends `null`
  /// for a banner with no destination configured, and an empty string is the
  /// same thing arriving from an older record.
  bool get hasLink => (link ?? '').trim().isNotEmpty;
}

@freezed
class HomCategoryPage with _$HomCategoryPage {
  const factory HomCategoryPage({
    int? page,
    int? limit,
    List<HomCategory>? data,
  }) = _HomCategoryPage;

  factory HomCategoryPage.fromJson(Map<String, dynamic> json) =>
      _$HomCategoryPageFromJson(json);
}

@freezed
class HomCategory with _$HomCategory {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomCategory({
    String? id,
    String? title,
    String? description,
    String? image,
    bool? hasPhoto,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) = _HomCategory;

  factory HomCategory.fromJson(Map<String, dynamic> json) =>
      _$HomCategoryFromJson(json);
}

@freezed
class HomClassPage with _$HomClassPage {
  const factory HomClassPage({
    int? page,
    int? limit,
    List<HomClass>? data,
  }) = _HomClassPage;

  factory HomClassPage.fromJson(Map<String, dynamic> json) =>
      _$HomClassPageFromJson(json);
}

@freezed
class HomNearClasses with _$HomNearClasses {
  const factory HomNearClasses({
    int? page,
    int? limit,
    List<HomClass>? data,
  }) = _HomNearClasses;

  factory HomNearClasses.fromJson(Map<String, dynamic> json) =>
      _$HomNearClassesFromJson(json);
}

@freezed
class HomClass with _$HomClass {
  const HomClass._();

  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomClass({
    String? id,
    HomBranch? branch,
    String? category,
    String? title,
    String? description,
    int? duration,
    num? price,
    num? trialPrice,
    bool? trialEnabled,
    int? minAge,
    int? maxAge,
    String? gender,

    /// Whose card this is, on the feed's `for_children` row — the child's
    /// first name. Null everywhere else.
    String? forChildName,
    bool? isActive,

    /// False when the centre has taken this class off sale. It still browses
    /// and still opens — only booking is closed, which the detail screen says
    /// on its CTA. Absent counts as visible.
    bool? isVisible,

    /// True for a CATALOGUE listing: a venue Lumi listed itself from a public
    /// directory rather than one that signed up. There is no contract behind
    /// it and nothing on it to sell, so the detail page draws NO bottom bar at
    /// all — not even the "booking available soon" one — and offers the
    /// centre's own social accounts instead. Absent counts as a real partner.
    ///
    /// Carried on the card as well as on the detail payload so the page knows
    /// on its first frame, before `/classes/:id` lands, that there is no
    /// button to draw.
    bool? isCatalog,
    bool? hasPhoto,
    String? image,
    double? distance,
    String? videoUrl,
    String? videoProvider,
    int? discountPercentage,
    // ── course fields (present only on cards from the `courses` section) ────
    bool? isCourse,
    /// How many trial lessons the course sells (normally 3).
    int? trialLessons,
    /// Price of the WHOLE course. `trialPrice` above is the trial total.
    ///
    /// For a course sold as LEVELS this is the CHEAPEST level's price — there is
    /// no single course price — and [priceFrom] is true so the card renders it
    /// as "from X".
    num? coursePrice,
    /// True when this course is sold as levels, so [coursePrice] is a floor.
    bool? priceFrom,
    /// How many levels are on sale. 0 for a course without levels.
    int? subcoursesCount,
    /// Cohort size for full enrolment. null = unlimited.
    int? seats,

    /// Which price this card is showing THIS user, as a raw string — read it
    /// through [priceKind]. See [CoursePriceKind] for what each one means.
    String? priceKind,

    /// The figure to print, in UZS. Zero only when [priceKind] is
    /// `trial_free`. Resolved per user by the server, so it is always the
    /// amount checkout would actually charge them next.
    num? cardPrice,

    /// Which trial lesson [cardPrice] buys, 1-based. null once the card has
    /// fallen through to quoting the whole course.
    int? trialLessonNo,

    /// Trial lessons this user has not used yet.
    int? trialLessonsLeft,

    /// How many lessons the whole course is sold as. null when the centre
    /// never stated a length.
    int? lessonsCount,

    /// `coursePrice / lessonsCount` — what one lesson of the course works out
    /// at. Informational: what the card OFFERS is [cardPrice], which comes from
    /// the trial prices the centre set, not from this division.
    num? perLessonPrice,

    /// The cheapest ticket in coins ("Lumi Coin"). Null or absent for a course
    /// — courses are money-only — and on a server that predates coins.
    num? newCoinPrice,

    /// The centre's own sale on this activity — running now or starting this
    /// week. Null for most cards, for every course, and on a server that
    /// predates sales. Not to be confused with [discountPercentage], which is
    /// Lumi's share of the class.
    @JsonKey(fromJson: ActivitySale.saleFromJson) ActivitySale? sale,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) = _HomClass;

  factory HomClass.fromJson(Map<String, dynamic> json) =>
      _$HomClassFromJson(json);

  /// [priceKind] as the typed value the card switches on. Never throws — an
  /// unmodelled kind resolves to [CoursePriceKind.unknown].
  CoursePriceKind get coursePriceKind => CoursePriceKind.fromKey(priceKind);

  /// Whether the figure this card is showing is a WHOLE-COURSE enrolment —
  /// the one purchase a "Lumi Start" packet never covers.
  ///
  /// A course still offering a trial is showing that trial lesson's price, and
  /// a packet does cover that — so "is a course" is the wrong question to
  /// ask here, and this is what every price line must ask instead.
  bool get showsWholeCoursePrice =>
      (isCourse ?? false) && !coursePriceKind.isTrial;
}

@freezed
class HomUpcomingClass with _$HomUpcomingClass {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomUpcomingClass({
    String? classId,
    String? scheduleId,
    String? bookingId,
    String? className,
    String? branchName,
    String? branchAddress,
    String? categoryName,
    DateTime? startTime,
    DateTime? endTime,
    int? count,
    String? distance,
    HomChildData? forChild,
    List<HomRelatedBooking>? relatedBookings,
  }) = _HomUpcomingClass;

  factory HomUpcomingClass.fromJson(Map<String, dynamic> json) =>
      _$HomUpcomingClassFromJson(json);
}

@freezed
class HomChildData with _$HomChildData {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomChildData({
    String? id,
    String? parentId,
    String? firstName,
    String? lastName,
    String? type,
    int? age,
    String? childAgeType,
    bool? isEligible,
    bool? hasPhoto,
    bool? isVerified,
    String? createdAt,
    String? updatedAt,
  }) = _HomChildData;

  factory HomChildData.fromJson(Map<String, dynamic> json) =>
      _$HomChildDataFromJson(json);
}

@freezed
class HomRelatedBooking with _$HomRelatedBooking {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomRelatedBooking({
    String? id,
    String? scheduleId,
    String? childId,
    String? bookingStatus,
    num? chargedCoinAmount,
    bool? isTrialBooking,
    String? attendanceStatus,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) = _HomRelatedBooking;

  factory HomRelatedBooking.fromJson(Map<String, dynamic> json) =>
      _$HomRelatedBookingFromJson(json);
}

/// One page of `discovery/for-children` — see `HomeRepository.getForChildren`.
class ForChildrenPage {
  const ForChildrenPage({
    required this.topics,
    required this.classes,
    required this.totalPages,
  });

  /// The topics the family picked that match anything, in the order they were
  /// picked — the screen's chips. The same on every page.
  final List<InterestTopic> topics;
  final List<HomClass> classes;
  final int totalPages;
}

class ClassesPage {
  final List<HomClass> classes;
  final int totalPages;

  /// Total number of matching items across all pages (for the "Все • N"
  /// result count). Falls back to 0 when the API omits it.
  final int total;

  /// The centres matching the same search, when the request asked for them.
  /// `null` when it did not — or when the server predates the parameter —
  /// which is different from an empty list: "none matched".
  final List<HomBranch>? branches;
  final int branchesTotal;

  const ClassesPage({
    required this.classes,
    required this.totalPages,
    this.total = 0,
    this.branches,
    this.branchesTotal = 0,
  });
}

class BranchesPage {
  final List<HomBranch> branches;
  final int totalPages;

  /// Total number of matching branches across all pages.
  final int total;

  const BranchesPage({
    required this.branches,
    required this.totalPages,
    this.total = 0,
  });
}

class ExploreResult {
  final List<HomClass> classes;
  final int classesPages;
  final List<HomBranch> branches;
  final int branchesPages;

  const ExploreResult({
    required this.classes,
    required this.classesPages,
    required this.branches,
    required this.branchesPages,
  });
}

/// Slim payload for the branch-detail "Classes" list — no categories or
/// banners, just paginated classes for one branch.
class BranchClassesPage {
  final List<HomClass> classes;
  final int classesPages;

  const BranchClassesPage({
    required this.classes,
    required this.classesPages,
  });
}

@freezed
class HomBranch with _$HomBranch {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomBranch({
    String? id,
    String? title,
    String? address,
    String? landmark,
    double? longitude,
    double? latitude,
    String? partnerId,
    String? managerId,
    String? description,
    double? distance,
    bool? isActive,
    bool? hasPhoto,
    String? image,
    List<String>? images,
    /// The centre's own "how to find us" clip, played from the branch page
    /// beside the map strip. A plain link — the player resolves the provider.
    String? videoUrl,

    /// True for a CATALOGUE centre — see [HomClass.isCatalog]. Nothing at this
    /// venue is bookable.
    bool? isCatalog,

    /// Where this centre can be found outside the app. Only a catalogue centre
    /// has any, and only `branches/:id/mobile` answers them — they take a join
    /// through to the owning brand, so the feed's cards carry nothing here.
    /// That is why the branch page refreshes itself on open.
    CentreSocials? socials,

    /// A real PARTNER's accounts, and its own phone numbers for this venue —
    /// what the branch page shows as the centre's contacts. Answered by
    /// `branches/:id/mobile` only, like [socials]; a field apart from it
    /// because [socials] means "catalogue venue, nothing to book here".
    CentreSocials? contactSocials,
    List<String>? supportPhones,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) = _HomBranch;

  factory HomBranch.fromJson(Map<String, dynamic> json) =>
      _$HomBranchFromJson(json);
}
