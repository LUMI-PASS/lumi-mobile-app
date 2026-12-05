import Flutter
import UIKit

/// `lumi_pass/app_icon`: switches the home screen icon between the usual
/// one and the alternate icons in Assets.xcassets (listed in the build
/// setting ASSETCATALOG_COMPILER_ALTERNATE_APP_ICON_NAMES).
///
/// iOS always shows its own "You have changed the icon" alert after a change,
/// so Flutter calls `setIcon` only when the wanted icon differs from the one
/// shown (this side checks again), and only while the app is active, which
/// iOS requires.
enum AppIconChannel {
  /// Icon name used in Dart → alternate icon set name (nil = primary icon).
  private static let names: [String: String?] = [
    "default": nil,
    "new_year": "AppIconNewYear",
  ]

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "lumi_pass/app_icon",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getIcon":
        result(current())
      case "setIcon":
        let wanted = (call.arguments as? [String: Any])?["icon"] as? String ?? "default"
        set(wanted, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func current() -> String {
    let shown = UIApplication.shared.alternateIconName
    return names.first { $0.value == shown }?.key ?? "default"
  }

  private static func set(_ wanted: String, result: @escaping FlutterResult) {
    let app = UIApplication.shared
    guard app.supportsAlternateIcons, let target = names[wanted] else {
      result(nil)
      return
    }
    guard app.alternateIconName != target else {
      result(nil)
      return
    }
    // iOS refuses the change unless the app is in the foreground.
    guard app.applicationState == .active else {
      result(FlutterError(code: "NOT_ACTIVE", message: "App not active", details: nil))
      return
    }
    app.setAlternateIconName(target) { error in
      DispatchQueue.main.async {
        if let error {
          result(FlutterError(
            code: "SET_ICON_FAILED",
            message: error.localizedDescription,
            details: nil
          ))
        } else {
          result(nil)
        }
      }
    }
  }
}
