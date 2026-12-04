import XCTest

/// Standalone #11 QR code scanner. The run enables camera media injection.
final class StandaloneQRScannerUITests: StandaloneUITestCase {

    func testQRScanner_CameraInjection() {
        openFeature(.qr)
        allowCameraIfPrompted()
        waitFor(app.navigationBars["Scan QR Code"])
        waitFor(text("Point your camera at a QR code"))
    }
}
