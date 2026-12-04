import XCTest

/// Standalone #2 Biometric test.
/// Pass/Fail rely on BrowserStack's injected "Biometric Authentication" mock alert (enableBiometric).
final class BiometricUITests: StandaloneUITestCase {

    func testBiometricPassThenFail() {
        openFeature(.biometric)
        assertVisible(["Biometric Authentication"])
        waitFor(button("Run biometric authentication test"))

        // Pass: success is shown, and Reset clears it.
        tap(button("Run biometric authentication test"))
        tap(app.alerts["Biometric Authentication"].buttons["Pass"])
        assertVisible(["Success", "Authentication succeeded."])
        tap(button("Reset biometric test"))
        XCTAssertFalse(text("Authentication succeeded.").exists)

        // Fail: a failed result with the system error text.
        tap(button("Run biometric authentication test"))
        tap(app.alerts["Biometric Authentication"].buttons["Fail"])
        waitFor(text("Failed"))
        waitFor(labelBeginsWith(.staticText, "The operation couldn’t be completed."))
        waitFor(button("Reset biometric test"))
    }
}
