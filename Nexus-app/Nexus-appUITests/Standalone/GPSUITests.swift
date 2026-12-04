import XCTest

/// Standalone #8 GPS test.
final class GPSUITests: StandaloneUITestCase {

    func testGPS() {
        openFeature(.gps)
        assertVisible(["GPS Location", "Get exact coordinates and reverse-geocoded address", "Tap to get your GPS location"])
        tap(button("Get GPS location"))
        allowLocationIfPrompted()
        waitFor(text("Locating…"))
    }
}
