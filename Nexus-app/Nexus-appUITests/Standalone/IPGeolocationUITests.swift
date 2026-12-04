import XCTest

/// Standalone #6 IP geolocation.
final class IPGeolocationUITests: StandaloneUITestCase {

    func testIPGeolocation() {
        openFeature(.ipGeo)
        assertVisible(["IP Geolocation", "Lookup your public IP address and geographic location", "Tap Lookup to fetch your IP location"])

        tap(button("Lookup IP geolocation"))
        assertVisible(["Location Details", "IP Address", "Country", "Region", "City", "Postal Code", "Full Address"])

        tap(button("Clear geolocation results"))
        waitFor(text("Tap Lookup to fetch your IP location"))
    }
}
