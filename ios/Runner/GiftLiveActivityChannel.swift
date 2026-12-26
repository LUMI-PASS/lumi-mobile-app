import ActivityKit
import Flutter
import Foundation

/// `lumi_pass/gift_live_activity`: Dart (`FirstPackGiftCountdown`) shows and
/// ends the first-pack gift's Lock Screen card through this.
///
/// - `show` starts the card, or updates the one already there. Answers false
///   where Live Activities are unavailable or switched off.
/// - `end` removes it.
enum GiftLiveActivityChannel {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "lumi_pass/gift_live_activity",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      guard #available(iOS 16.2, *) else {
        result(false)
        return
      }
      switch call.method {
      case "show":
        guard let args = call.arguments as? [String: Any], let gift = Gift(args) else {
          result(FlutterError(code: "BAD_ARGS", message: "Missing arguments", details: nil))
          return
        }
        Task {
          let shown = await show(gift)
          DispatchQueue.main.async { result(shown) }
        }
      case "end":
        Task {
          await end { _ in true }
          DispatchQueue.main.async { result(true) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // A card whose deadline passed while the app was closed stays on the Lock
    // Screen until something ends it.
    if #available(iOS 16.2, *) {
      Task { await end { $0.content.state.endsAt <= Date() } }
    }
  }

  @available(iOS 16.2, *)
  private struct Gift {
    let deepLink: String
    let state: GiftActivityAttributes.ContentState

    init?(_ args: [String: Any]) {
      guard
        let endsAtMs = args["endsAtMs"] as? NSNumber,
        let deepLink = args["deepLink"] as? String,
        let badge = args["badge"] as? String,
        let title = args["title"] as? String,
        let subtitle = args["subtitle"] as? String,
        let leftLabel = args["leftLabel"] as? String,
        let buttonLabel = args["buttonLabel"] as? String,
        let endedLabel = args["endedLabel"] as? String
      else { return nil }
      self.deepLink = deepLink
      self.state = GiftActivityAttributes.ContentState(
        endsAt: Date(timeIntervalSince1970: endsAtMs.doubleValue / 1000),
        badge: badge,
        title: title,
        subtitle: subtitle,
        leftLabel: leftLabel,
        buttonLabel: buttonLabel,
        endedLabel: endedLabel
      )
    }
  }

  @available(iOS 16.2, *)
  private static func show(_ gift: Gift) async -> Bool {
    guard ActivityAuthorizationInfo().areActivitiesEnabled, gift.state.endsAt > Date() else {
      await end { _ in true }
      return false
    }
    // The deadline as the stale date: the system redraws the card then, and it
    // drops its timer and button even with the app closed.
    let content = ActivityContent(state: gift.state, staleDate: gift.state.endsAt)

    // One card at a time, updated in place, so a refresh or a new language
    // does not make it leave and come back.
    let live = Activity<GiftActivityAttributes>.activities.first {
      $0.activityState == .active
    }
    await end { $0.id != live?.id }
    if let live {
      if live.content.state != gift.state { await live.update(content) }
      return true
    }

    do {
      _ = try Activity.request(
        attributes: GiftActivityAttributes(deepLink: gift.deepLink),
        content: content,
        pushType: nil
      )
      return true
    } catch {
      NSLog("GiftLiveActivity: request failed: \(error)")
      return false
    }
  }

  @available(iOS 16.2, *)
  private static func end(
    where shouldEnd: (Activity<GiftActivityAttributes>) -> Bool
  ) async {
    for activity in Activity<GiftActivityAttributes>.activities where shouldEnd(activity) {
      await activity.end(nil, dismissalPolicy: .immediate)
    }
  }
}
