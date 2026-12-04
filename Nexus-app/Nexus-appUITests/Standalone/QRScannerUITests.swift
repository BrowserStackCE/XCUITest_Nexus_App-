import XCTest

/// Standalone #11 QR code scanner. Opens the scanner and accepts the camera permission.
/// Scanning an injected QR image is not covered: the scanner viewfinder stays black with camera injection.
final class QRScannerUITests: StandaloneUITestCase {

    func testQRScanner() {
        openFeature(.qr)
        allowCameraIfPrompted()
        waitFor(app.navigationBars["Scan QR Code"])
        waitFor(text("Point your camera at a QR code"))
    }
}
