// Author: John Grimes
//
// Keeps a camera at 1080p. macOS shares one format between all apps using a
// camera, so an app that asks for less lowers the quality for the others.
// Usage: camera-hd <camera name>

import AVFoundation

/// Logs a message to stderr, which launchd writes to the log file.
func log(_ message: String) {
  FileHandle.standardError.write(Data("\(Date().ISO8601Format()) \(message)\n".utf8))
}

/// Finds the camera, or nil if it is not connected.
func findCamera() -> AVCaptureDevice? {
  AVCaptureDevice.DiscoverySession(
    deviceTypes: [.external], mediaType: .video, position: .unspecified
  ).devices.first { $0.localizedName == name }
}

/// Sets the camera to 1080p if it is using another format.
///
/// An app can hold the camera's lock while it starts capturing, as Firefox
/// does, so this tries again until the lock is free.
func restore(_ camera: AVCaptureDevice, to hd: AVCaptureDevice.Format) {
  let active = camera.activeFormat.formatDescription
  if isHD(active) { return }
  do {
    try camera.lockForConfiguration()
  } catch {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { restore(camera, to: hd) }
    return
  }
  camera.activeFormat = hd
  camera.unlockForConfiguration()
  let size = CMVideoFormatDescriptionGetDimensions(active)
  log("Restored 1080p from \(size.width)x\(size.height)")
}

guard CommandLine.arguments.count == 2 else {
  log("Usage: camera-hd <camera name>")
  exit(1)
}
let name = CommandLine.arguments[1]
let camera = findCamera()

// Restart through launchd whenever the camera is connected or disconnected.
let connectionObservers = [
  AVCaptureDevice.wasConnectedNotification, AVCaptureDevice.wasDisconnectedNotification,
].map {
  NotificationCenter.default.addObserver(forName: $0, object: nil, queue: .main) { _ in
    if findCamera()?.uniqueID != camera?.uniqueID {
      log("\(name) was connected or disconnected, restarting")
      exit(0)
    }
  }
}

var formatObserver: NSKeyValueObservation?
if let camera {
  guard let hd = camera.formats.first(where: { isHD($0.formatDescription) }) else {
    log("\(name) does not support 1080p")
    exit(1)
  }
  formatObserver = camera.observe(\.activeFormat) { _, _ in
    DispatchQueue.main.async { restore(camera, to: hd) }
  }
  restore(camera, to: hd)
  log("Ready")
} else {
  log("Waiting for \(name)")
}
RunLoop.main.run()
