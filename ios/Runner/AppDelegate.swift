import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "scripture_forge/export",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "save" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
            let name = args["name"] as? String,
            name == (name as NSString).lastPathComponent,
            let bytes = args["bytes"] as? FlutterStandardTypedData,
            let scene = UIApplication.shared.connectedScenes
              .compactMap({ $0 as? UIWindowScene })
              .first(where: { $0.activationState == .foregroundActive }),
            var controller = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
      else {
        result(FlutterError(code: "export", message: "A exportação não pode ser iniciada.", details: nil))
        return
      }
      while let next = controller.presentedViewController { controller = next }
      let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      let url = folder.appendingPathComponent(name)
      do {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try bytes.data.write(to: url)
      } catch {
        try? FileManager.default.removeItem(at: folder)
        result(FlutterError(code: "export", message: "Falha ao preparar o arquivo.", details: nil))
        return
      }
      let picker = UIActivityViewController(activityItems: [url], applicationActivities: nil)
      picker.popoverPresentationController?.sourceView = controller.view
      picker.popoverPresentationController?.sourceRect = controller.view.bounds
      picker.completionWithItemsHandler = { _, completed, _, error in
        try? FileManager.default.removeItem(at: folder)
        if let error = error {
          result(FlutterError(code: "export", message: error.localizedDescription, details: nil))
        } else {
          result(completed)
        }
      }
      controller.present(picker, animated: true)
    }
  }
}
