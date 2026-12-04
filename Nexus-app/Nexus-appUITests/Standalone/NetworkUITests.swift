import XCTest

/// Standalone #7 Network test.
final class NetworkUITests: StandaloneUITestCase {

    func testNetwork() {
        openFeature(.network)
        waitFor(app.navigationBars["Network Test"])
        assertVisible(["Connected", "Network Details", "Interface", "Metered (Cellular)", "Low Data Mode", "Est. Speed", "Measured Speed"])
    }
}
