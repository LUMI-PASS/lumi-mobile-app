import ActivityKit
import SwiftUI
import WidgetKit

/// The first-pack gift: what it is and how long is left. A tap anywhere opens
/// the Lumi Coin page.
struct GiftLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: GiftActivityAttributes.self) { context in
      GiftCard(state: context.state, isStale: context.isStale)
        .widgetURL(URL(string: context.attributes.deepLink))
        .activityBackgroundTint(GiftPalette.gold)
        .activitySystemActionForegroundColor(GiftPalette.ink)
    } dynamicIsland: { context in
      let state = context.state
      let ended = context.isStale || state.endsAt <= .now
      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          GiftArt(size: 40)
        }
        DynamicIslandExpandedRegion(.trailing) {
          if !ended {
            GiftTimer(endsAt: state.endsAt)
              .font(.system(size: 18, weight: .bold))
              .foregroundStyle(GiftPalette.gold)
              .frame(maxWidth: 96)
          }
        }
        DynamicIslandExpandedRegion(.bottom) {
          HStack(spacing: 12) {
            Text(ended ? state.endedLabel : state.title)
              .font(.system(size: 16, weight: .semibold))
              .foregroundStyle(.white)
              .lineLimit(1)
              .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            if !ended {
              GiftButton(
                label: state.buttonLabel, fill: GiftPalette.gold, text: GiftPalette.ink)
            }
          }
        }
      } compactLeading: {
        Text(state.badge)
          .font(.system(size: 14, weight: .bold))
          .foregroundStyle(GiftPalette.gold)
      } compactTrailing: {
        if !ended {
          GiftTimer(endsAt: state.endsAt)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: 64)
        }
      } minimal: {
        Text(state.badge)
          .font(.system(size: 12, weight: .bold))
          .foregroundStyle(GiftPalette.gold)
      }
      .widgetURL(URL(string: context.attributes.deepLink))
      .keylineTint(GiftPalette.gold)
    }
  }
}

/// The Lock Screen card, in the Home banner's own colours: ink on gold.
private struct GiftCard: View {
  let state: GiftActivityAttributes.ContentState
  let isStale: Bool

  /// The system flips `isStale` at the deadline and redraws, which takes the
  /// timer and the button away even when the app is not running.
  private var ended: Bool { isStale || state.endsAt <= .now }

  var body: some View {
    HStack(spacing: 12) {
      GiftArt(size: 56)
      VStack(alignment: .leading, spacing: 4) {
        Text(state.subtitle)
          .font(.system(size: 13, weight: .medium))
          .opacity(0.8)
          .lineLimit(1)
        Text(ended ? state.endedLabel : state.title)
          .font(.system(size: 17, weight: .bold))
          .lineLimit(2)
          .minimumScaleFactor(0.8)
      }
      Spacer(minLength: 8)
      if !ended {
        VStack(alignment: .trailing, spacing: 6) {
          GiftTimer(endsAt: state.endsAt)
            .font(.system(size: 20, weight: .bold))
            .frame(maxWidth: 104, alignment: .trailing)
            .accessibilityLabel(state.leftLabel)
          GiftButton(label: state.buttonLabel, fill: GiftPalette.ink, text: GiftPalette.gold)
        }
      }
    }
    .foregroundStyle(GiftPalette.ink)
    .padding(16)
  }
}

/// Ticks on its own: the system draws it, so the app sends nothing while it
/// counts.
private struct GiftTimer: View {
  let endsAt: Date

  var body: some View {
    // A range whose end is before its start traps, hence the max().
    Text(timerInterval: Date.now...max(endsAt, Date.now), countsDown: true)
      .monospacedDigit()
      .multilineTextAlignment(.trailing)
      .lineLimit(1)
      .minimumScaleFactor(0.7)
  }
}

private struct GiftButton: View {
  let label: String
  let fill: Color
  let text: Color

  var body: some View {
    Text(label)
      .font(.system(size: 14, weight: .bold))
      .foregroundStyle(text)
      .lineLimit(1)
      .padding(.horizontal, 14)
      .padding(.vertical, 7)
      .background(Capsule().fill(fill))
  }
}

private struct GiftArt: View {
  let size: CGFloat

  var body: some View {
    Image("GiftCoins")
      .resizable()
      .scaledToFit()
      .frame(width: size, height: size)
      .accessibilityHidden(true)
  }
}

private enum GiftPalette {
  /// `AppColors.coinGold` and `AppColors.ink`.
  static let gold = Color(red: 1, green: 203 / 255, blue: 31 / 255)
  static let ink = Color(red: 21 / 255, green: 20 / 255, blue: 26 / 255)
}
