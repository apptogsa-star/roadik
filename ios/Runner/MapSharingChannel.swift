import Flutter
import Foundation

final class MapSharingChannel {
    private let channel: FlutterMethodChannel
    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: "com.goroadik.app/map_sharing",
            binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            let args = call.arguments as? [String: Any] ?? [:]
            switch call.method {
            case "syncSession":
                do {
                    try SharingSessionStore.save(token: args["token"] as? String)
                    if let locale = args["locale"] as? String {
                        SharingSessionStore.defaults?.set(locale, forKey: "locale")
                    }
                    result(nil)
                } catch {
                    result(FlutterError(code: "SHARING_SESSION",
                        message: "Sharing session could not be synchronized", details: nil))
                }
            case "preferChat":
                SharingSessionStore.defaults?.set(args["reference"] as? String,
                    forKey: "preferredReference")
                SharingSessionStore.defaults?.set(Date().timeIntervalSince1970,
                    forKey: "preferredAt")
                result(nil)
            case "getPendingShare", "ackShare": result(nil)
            default: result(FlutterMethodNotImplemented)
            }
        }
    }
}
