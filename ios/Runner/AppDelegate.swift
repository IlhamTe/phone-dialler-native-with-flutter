import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller = window?.rootViewController as! FlutterViewController
    let diallerChannel = FlutterMethodChannel(
      name: "com.example.app/dialler",
      binaryMessenger: controller.binaryMessenger
    )

    diallerChannel.setMethodCallHandler { [weak self] (call, result) in
      guard call.method == "makeCall" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard let args = call.arguments as? [String: Any],
      let phoneNumber = args["phoneNumber"] as? String else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENT",
            message: "Phone number is missing or invalid.",
            details: nil
          )
        )
        return
      }

      self?.initiateCall(phoneNumber: phoneNumber, result: result)
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - Call Logic
  private func initiateCall(phoneNumber: String, result: @escaping FlutterResult) {
    // Sanitize: keep digits, +, #, *
    let sanitized = phoneNumber
    .components(separatedBy: CharacterSet(charactersIn: "0123456789+#*").inverted)
    .joined()

    guard !sanitized.isEmpty else {
      result(
        FlutterError(
          code: "INVALID_NUMBER",
          message: "Phone number '\(phoneNumber)' contains no valid characters.",
          details: nil
        )
      )
      return
    }

    guard let url = URL(string: "telprompt://\(sanitized)") else {
      result(
        FlutterError(
          code: "URL_ERROR",
          message: "Could not construct a valid telprompt:// URL.",
          details: nil
        )
      )
      return
    }

    guard UIApplication.shared.canOpenURL(url) else {
      result(
        FlutterError(
          code: "NOT_SUPPORTED",
          message: "This device cannot make phone calls.",
          details: nil
        )
      )
      return
    }

    UIApplication.shared.open(url, options: [:]) { success in
      if success {
        result(true)
      } else {
        result(
          FlutterError(
            code: "CALL_FAILED",
            message: "Failed to open the dialler for number: \(sanitized)",
            details: nil
          )
        )
      }
    }
  }
}
