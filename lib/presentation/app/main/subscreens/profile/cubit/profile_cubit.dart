import 'dart:async';

import 'package:dio/dio.dart';
import 'package:lumi_pass/common/base/base_cubit.dart';
import 'package:lumi_pass/common/gen/strings.dart';
import 'package:lumi_pass/common/utils/avatar_notifier.dart';
import 'package:lumi_pass/common/utils/display_name_notifier.dart';
import 'package:lumi_pass/data/api_model/child_model/child_model.dart';
import 'package:lumi_pass/data/api_model/home_model/home_model.dart';
import 'package:lumi_pass/data/service/referral/referral_coordinator.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/data/service/saved_activity_store.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/domain/repo/auth/auth_repository.dart';
import 'package:lumi_pass/domain/repo/home/home_repository.dart';
import 'package:lumi_pass/domain/repo/referrals/referral_repository.dart';
import 'package:lumi_pass/presentation/app/cubit/app_cubit.dart';
import 'package:injectable/injectable.dart';

import 'profile_state.dart';

@injectable
class ProfileCubit extends BaseCubit<ProfileBuildable, ProfileListenable> {
  ProfileCubit(
    this._storage,
    this._repo,
    this._referralRepo,
    this._referrals,
  ) : super(const ProfileBuildable());
  final Storage _storage;
  final HomeRepository _repo;
  final ReferralRepository _referralRepo;
  final ReferralCoordinator _referrals;

  bool _showDeletedBanner = false;
  bool get showDeletedBanner => _showDeletedBanner;

  void dismissDeletedBanner() {
    _showDeletedBanner = false;
    build((b) => b.copyWith());
  }

  Future<void> load() => _load(silent: false);

  /// Silent refresh (used on tab focus) — no spinner.
  Future<void> refreshSilently() => _load(silent: true);

  /// The invite card's data. Best-effort: a failure keeps the
  /// last good answer (or none), which hides the card instead of breaking the
  /// profile. A code left pending by a network blip is retried first, so the
  /// "Have a referral code?" row reflects it.
  Future<void> _loadReferral() async {
    if (!_referrals.isSignedIn) return;
    try {
      await _referrals.applyPendingSilently();
      final me = await _referralRepo.getMe();
      build((b) => b.copyWith(referral: me));
    } catch (e) {
      log.w('referral load failed: $e');
    }
  }

  /// After the "Have a referral code?" sheet applied one.
  Future<void> refreshReferral() => _loadReferral();

  Future<void> _load({required bool silent}) async {
    if (!silent) build((b) => b.copyWith(isLoading: true));
    unawaited(_loadReferral());
    try {
      final results = await Future.wait([
        _repo.getProfileData(),
        _repo.getParentProfile(),
      ]);
      final user = results[0] as HomForUser;
      final parent = results[1] as ParentProfileResult;

      final trialSummary = parent.trialSummary;
      final trialByChildId = <String, TrialSummaryChild>{};
      if (trialSummary != null) {
        for (final entry in trialSummary.children) {
          if (entry.childId != null) {
            trialByChildId[entry.childId!] = entry;
          }
        }
      }

      final children = parent.children.map((child) {
        final trial = trialByChildId[child.id];
        if (trial != null) {
          return child.copyWith(
            remainingTrials: trial.remainingTrials,
            coinsIntoUnlockCycle: trial.coinsIntoUnlockCycle,
            coinsToNextUnlock: trial.coinsToNextUnlock,
            nextUnlockAtTotalPaidCoins: trial.nextUnlockAtTotalPaidCoins,
            unlockThresholdCoin: trialSummary?.unlockThresholdCoin,
          );
        }
        return child;
      }).toList();

      build((b) => b.copyWith(
            user: user,
            children: children,
            trialSummary: trialSummary,
          ));
    } on DioException catch (error) {
      if (silent) return;
      if (error.response?.statusCode == 500 ||
          error.response?.statusCode == 502) {
        display.error(Strings.serverErrorTryLater);
      } else if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        display.error(Strings.connectionError);
      }
    } catch (_) {
    } finally {
      if (!silent) build((b) => b.copyWith(isLoading: false));
    }
  }

  /// Clearing the box isn't enough on its own: these notifiers are in memory and
  /// outlive the sign-out, so without this the next user to sign in on this run
  /// is greeted by the previous user's name and avatar until the API answers.
  Future<void> _clearSession() async {
    await _storage.logout();
    // Same reason as the notifiers below: the saved ids are held in memory.
    await getIt<SavedActivityStore>().reset();
    displayNameNotifier.value = null;
    parentAvatarNotifier.value = null;
    // AppCubit outlives the session, so the plan has to be dropped from its
    // state too — clearing the box alone would leave the next account signed
    // in on this run showing the previous buyer's discounted prices.
    getIt<AppCubit>().clearSession();
  }

  /// The server-side half of signing out, which used to be skipped:
  /// [AuthRepository.logout] logs `logout`, unregisters this phone's push
  /// token and clears the analytics user id. Without it a signed-out phone kept
  /// receiving the previous account's pushes (the backend still mapped the
  /// device token to them) and later events were attributed to that account.
  /// Runs before [_clearSession] because it needs the access token and user id
  /// still in storage. Best-effort and capped, so a bad network never blocks
  /// signing out.
  Future<void> _signOutRemotely() async {
    try {
      await getIt<AuthRepository>()
          .logout()
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  Future<void> logout() => callable(
        future: _signOutRemotely().then((_) => _clearSession()),
        buildOnStart: () => buildable.copyWith(isLoading: true),
        invokeOnData: (data) => const ProfileListenable(
          effect: ProfileEffect.login,
        ),
        onErrorData: (error) => display.error(error),
        buildOnDone: () => buildable.copyWith(isLoading: false),
      );

  Future<void> deleteAccount() => callable(
        future: _clearSession().then((_) => _showDeletedBanner = true),
        buildOnStart: () => buildable.copyWith(isLoading: true),
        invokeOnData: (_) => const ProfileListenable(
          effect: ProfileEffect.deleted,
        ),
        onErrorData: (error) => display.error(error),
        buildOnDone: () => buildable.copyWith(isLoading: false),
      );
}
