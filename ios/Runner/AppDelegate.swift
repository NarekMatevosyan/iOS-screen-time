import UIKit
import Flutter
import SwiftUI
//import FamilyControls

@main
@objc class AppDelegate: FlutterAppDelegate {

  private var pendingResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "screen_time_channel",
      binaryMessenger: controller.binaryMessenger
    )

      channel.setMethodCallHandler { [weak self] call, result in
          guard let self else {
              result(FlutterError(code: "NO_SELF", message: "Instance deallocated", details: nil))
              return
          }

          switch call.method {

          case "openScreenTimeScreen":

              Task { [weak self] in
                  guard let self else {
                      result(FlutterError(code: "NO_SELF", message: "Instance deallocated", details: nil))
                      return
                  }

                  do {
//                      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)

                      self.pendingResult = result
                      self.presentNative()

                  } catch {
                      result(FlutterError(
                          code: "PERMISSION_DENIED",
                          message: "Screen Time permission denied",
                          details: error.localizedDescription
                      ))
                  }
              }

          case "requestScreenTimePermission":

              Task {
                  do {
//                      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                      result(true)

                  } catch {
                      result(false)
                  }
              }

          default:
              result(FlutterMethodNotImplemented)
          }
      }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func presentNative() {
    let view = ScreenTimeRootView(
      onSubmit: { [weak self] payload in
        guard let self else { return }
        self.pendingResult?(payload)
        self.pendingResult = nil
        self.window?.rootViewController?.dismiss(animated: true)
      },
      onCancel: { [weak self] in
        guard let self else { return }
        self.pendingResult?(nil)
        self.pendingResult = nil
        self.window?.rootViewController?.dismiss(animated: true)
      }
    )

    let vc = UIHostingController(rootView: view)
    vc.modalPresentationStyle = UIModalPresentationStyle.pageSheet
    window?.rootViewController?.present(vc, animated: true)
  }
}
