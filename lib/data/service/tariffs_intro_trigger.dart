import 'package:flutter/foundation.dart' show ValueNotifier, debugPrint;
import 'package:lumi_pass/common/base/base_storage.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/di/injection.dart';

/// Bumped the moment the tariffs intro falls due, so it goes up over the
/// screen the user is on instead of waiting for the next launch. MainPage
/// listens — see `showTariffsIntroIfDue`.
final ValueNotifier<int> tariffsIntroDue = ValueNotifier<int>(0);

/// Decides WHEN the full-screen tariffs are shown — once per account, after
/// the user has shown some interest in the catalogue rather than the moment
/// they sign in.
///
/// Two moments have to have happened, in either order:
///
/// * a detail page opened and left ([detailPageExplored]) — an activity, a
///   course or a centre;
/// * a search run or a filter applied ([searchedOrFiltered]).
///
/// Whichever lands second puts the intro on the slate (`tariffsIntroOwed`) and
/// bumps [tariffsIntroDue]. The debt is kept on disk so an app killed in
/// between still shows them, and is spent only where they are actually put on
/// screen (`tariffsIntroShown`, set by `showTariffsIntroIfDue`) — nothing on
/// sale, or no connection, leaves the debt standing for the next try instead
/// of burning the one showing on a screen nobody saw.
///
/// Both halves are recorded on the way OUT of the thing that counts: the
/// detail page at `dispose`, never while it is being read. Otherwise a user
/// who had already searched would have the tariffs thrown over an activity
/// they just opened.
class TariffsIntroTrigger {
  TariffsIntroTrigger(this._storage);

  static final TariffsIntroTrigger instance =
      TariffsIntroTrigger(getIt<Storage>());

  final Storage _storage;

  /// A detail page the user opened and left — activity, course or centre.
  Future<void> detailPageExplored() =>
      _record(_storage.tariffsIntroDetailSeen);

  /// A search the user ran, or a filter they applied. Any of them counts: a
  /// typed term, the filter sheet, a category.
  Future<void> searchedOrFiltered() =>
      _record(_storage.tariffsIntroSearchSeen);

  /// Writes down one of the two halves, and puts the intro on the slate once
  /// both are in. Never throws — a prompt is not worth breaking a screen over.
  Future<void> _record(BaseStorage<bool?> half) async {
    try {
      // Already seen, or already waiting to be seen: nothing left to record.
      if (_storage.tariffsIntroShown() == true) return;
      if (_storage.tariffsIntroOwed() == true) return;

      if (half() != true) await half.set(true);

      if (_storage.tariffsIntroDetailSeen() != true) return;
      if (_storage.tariffsIntroSearchSeen() != true) return;

      await _storage.tariffsIntroOwed.set(true);
      tariffsIntroDue.value++;
    } catch (e) {
      debugPrint('TariffsIntroTrigger: record failed — $e');
    }
  }
}
