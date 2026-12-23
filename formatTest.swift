// Author: John Grimes

import CoreMedia

@main
struct FormatTest {
  /// Builds a video format description of the given pixel format and size.
  static func format(_ type: CMVideoCodecType, _ width: Int32, _ height: Int32)
    -> CMFormatDescription
  {
    var description: CMFormatDescription?
    CMVideoFormatDescriptionCreate(
      allocator: nil, codecType: type, width: width, height: height, extensions: nil,
      formatDescriptionOut: &description)
    return description!
  }

  static func main() {
    let compressed = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
    let uncompressed = kCVPixelFormatType_422YpCbCr8_yuvs
    // The 30 fps 1080p format is the one to keep.
    precondition(isHD(format(compressed, 1920, 1080)), "accepts 1080p")
    // The formats that Zoom and Firefox switch to are not.
    precondition(!isHD(format(compressed, 1280, 720)), "rejects 720p")
    precondition(!isHD(format(uncompressed, 640, 480)), "rejects 480p")
    // Uncompressed 1080p only runs at 5 fps on the C925e.
    precondition(!isHD(format(uncompressed, 1920, 1080)), "rejects uncompressed 1080p")
    print("format tests passed")
  }
}
