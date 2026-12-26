import ActivityKit
import Foundation

/// The first-pack gift's countdown on the Lock Screen and in the Dynamic
/// Island. Compiled into both the Runner and GiftWidget targets: the app
/// starts, updates and ends the activity, the extension draws it.
///
/// Every text is content state, sent from Dart in the app's language. The
/// extension has no strings of its own.
@available(iOS 16.2, *)
struct GiftActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    /// The deadline the server keeps; the timer counts down to it.
    var endsAt: Date
    /// "+10"
    var badge: String
    /// "+10 Lumi Coin as a gift"
    var title: String
    /// "First pack gift"
    var subtitle: String
    /// "Time left"
    var leftLabel: String
    /// "Get it"
    var buttonLabel: String
    /// "Time is up", once the deadline has passed.
    var endedLabel: String
  }

  /// The `lumi://` link a tap opens.
  var deepLink: String
}
