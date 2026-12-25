import AVFoundation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var mapSharingChannel: MapSharingChannel?
  private let thumbChannel = "com.goroadik.app/video_thumbnail"
  private let notificationSettingsChannel = "com.goroadik.app/notification_settings"
  private let thumbQueue = DispatchQueue(
    label: "com.goroadik.app.thumb",
    qos: .utility,
    attributes: .concurrent
  )
  private let thumbSemaphore = DispatchSemaphore(value: 3)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      mapSharingChannel = MapSharingChannel(messenger: controller.binaryMessenger)
      let settingsChannel = FlutterMethodChannel(
        name: notificationSettingsChannel,
        binaryMessenger: controller.binaryMessenger
      )
      settingsChannel.setMethodCallHandler { call, result in
        guard call.method == "openNotificationSettings" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let primaryUrlString: String
        if #available(iOS 16.0, *) {
          primaryUrlString = UIApplication.openNotificationSettingsURLString
        } else {
          primaryUrlString = UIApplication.openSettingsURLString
        }
        DispatchQueue.main.async {
          let openFallback = {
            guard let fallbackUrl = URL(string: UIApplication.openSettingsURLString) else {
              result(false)
              return
            }
            UIApplication.shared.open(fallbackUrl, options: [:]) { opened in
              result(opened)
            }
          }
          if let primaryUrl = URL(string: primaryUrlString) {
            UIApplication.shared.open(primaryUrl, options: [:]) { opened in
              if opened || primaryUrlString == UIApplication.openSettingsURLString {
                result(opened)
              } else {
                openFallback()
              }
            }
          } else {
            openFallback()
          }
        }
      }
      let channel = FlutterMethodChannel(
        name: thumbChannel,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "extractFrame",
              let args = call.arguments as? [String: Any],
              let videoUrl = args["videoUrl"] as? String,
              let outputPath = args["outputPath"] as? String else {
          result(nil)
          return
        }
        let maxWidth = (args["maxWidth"] as? Int) ?? 360
        self?.extractSingleFrame(
          videoUrl: videoUrl,
          outputPath: outputPath,
          maxWidth: maxWidth,
          completion: result
        )
      }
    }

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    application.registerForRemoteNotifications()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func extractSingleFrame(
    videoUrl: String,
    outputPath: String,
    maxWidth: Int,
    completion: @escaping FlutterResult
  ) {
    thumbQueue.async { [weak self] in
      guard let self = self else {
        DispatchQueue.main.async { completion(nil) }
        return
      }
      self.thumbSemaphore.wait()
      defer { self.thumbSemaphore.signal() }

      let fileUrl = URL(fileURLWithPath: outputPath)
      if FileManager.default.fileExists(atPath: outputPath) {
        DispatchQueue.main.async { completion(outputPath) }
        return
      }
      guard let url = URL(string: videoUrl) else {
        DispatchQueue.main.async { completion(nil) }
        return
      }
      let parentDir = fileUrl.deletingLastPathComponent()
      try? FileManager.default.createDirectory(at: parentDir, withIntermediateDirectories: true)

      let asset = AVURLAsset(url: url)
      let generator = AVAssetImageGenerator(asset: asset)
      generator.appliesPreferredTrackTransform = true
      generator.requestedTimeToleranceBefore = .positiveInfinity
      generator.requestedTimeToleranceAfter = .positiveInfinity
      let clamped = min(max(maxWidth, 160), 480)
      let limit = CGFloat(clamped)
      generator.maximumSize = CGSize(width: limit, height: limit * 1.8)

      let candidates = [CMTime.zero, CMTime(seconds: 0.5, preferredTimescale: 600)]
      for time in candidates {
        if let cgImage = try? generator.copyCGImage(at: time, actualTime: nil) {
          let image = UIImage(cgImage: cgImage)
          if let data = image.jpegData(compressionQuality: 0.74) {
            do {
              try data.write(to: fileUrl, options: .atomic)
              DispatchQueue.main.async { completion(outputPath) }
              return
            } catch {
              // Ignore write collision and check if another worker succeeded.
              if FileManager.default.fileExists(atPath: outputPath) {
                DispatchQueue.main.async { completion(outputPath) }
                return
              }
            }
          }
        }
      }
      DispatchQueue.main.async { completion(nil) }
    }
  }
}
