// Author: John Grimes

import CoreMedia

/// Checks whether a camera format is 1080p at full frame rate.
///
/// Cameras such as the C925e also offer uncompressed 1080p, but USB 2 limits it
/// to 5 fps, so only the format decompressed by macOS is accepted.
func isHD(_ format: CMFormatDescription) -> Bool {
  let size = CMVideoFormatDescriptionGetDimensions(format)
  return size.width == 1920 && size.height == 1080
    && CMFormatDescriptionGetMediaSubType(format)
      == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
}
