import Flutter
import Foundation
import Photos

/// Handles `com.colorlab.color/media_export` MethodChannel.
/// Images are saved to the Photos library; audio is copied to Documents/C.O.L.O.R.
/// where the Files app can access it.
class MediaExportChannelHandler: NSObject {

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: "com.colorlab.color/media_export",
            binaryMessenger: messenger
        )
        let instance = MediaExportChannelHandler()
        channel.setMethodCallHandler(instance.handle)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == "saveToDevice" else {
            result(FlutterMethodNotImplemented)
            return
        }
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String,
              let fileName = args["fileName"] as? String,
              let mediaType = args["mediaType"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                                message: "path, fileName and mediaType are required",
                                details: nil))
            return
        }
        guard FileManager.default.fileExists(atPath: path) else {
            result(FlutterError(code: "NOT_FOUND",
                                message: "Attachment file does not exist",
                                details: nil))
            return
        }
        let safeName = fileName.replacingOccurrences(
            of: "[\\\\/:*?\"<>|]", with: "_", options: .regularExpression)
        if mediaType == "image" {
            saveImage(path: path, fileName: safeName, result: result)
        } else {
            saveAudio(path: path, fileName: safeName, result: result)
        }
    }

    private func saveImage(path: String, fileName: String, result: @escaping FlutterResult) {
        let requestAuthorization: (@escaping (PHAuthorizationStatus) -> Void) -> Void = { completion in
            if #available(iOS 14, *) {
                PHPhotoLibrary.requestAuthorization(for: .addOnly, handler: completion)
            } else {
                PHPhotoLibrary.requestAuthorization(completion)
            }
        }
        requestAuthorization { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    result(FlutterError(code: "PERMISSION_DENIED",
                                        message: "Photo library permission denied",
                                        details: nil))
                }
                return
            }
            let url = URL(fileURLWithPath: path)
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAssetFromImage(atFileURL: url)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        result("Photos/\(fileName)")
                    } else {
                        result(FlutterError(code: "SAVE_ERROR",
                                            message: error?.localizedDescription ?? "Failed to save image",
                                            details: nil))
                    }
                }
            }
        }
    }

    private func saveAudio(path: String, fileName: String, result: @escaping FlutterResult) {
        do {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let dir = docs.appendingPathComponent("C.O.L.O.R.", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let target = dir.appendingPathComponent(fileName)
            if FileManager.default.fileExists(atPath: target.path) {
                try FileManager.default.removeItem(at: target)
            }
            try FileManager.default.copyItem(at: URL(fileURLWithPath: path), to: target)
            result(target.path)
        } catch {
            result(FlutterError(code: "SAVE_ERROR",
                                message: error.localizedDescription,
                                details: nil))
        }
    }
}
