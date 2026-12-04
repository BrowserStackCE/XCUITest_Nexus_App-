import XCTest

/// Phone + 6-digit OTP verification (OTP-1..5), demo mode accepts any 6 digits.
final class OTPVerificationUITests: NexusUITestCase {

    /// Types the credentials and waits for Sign In to enable before tapping it (iOS 27 cloud devices update the button late).
    private func signInWhenEnabled() {
        enter(NexusData.email, into: field("Email address"))
        enter(NexusData.password, into: app.secureTextFields["Password"])
        let signIn = button("Sign In")
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: signIn)
        XCTAssertEqual(XCTWaiter().wait(for: [enabled], timeout: timeout), .completed, "Sign In should be enabled with valid credentials")
        signIn.tap()
    }

    func testSendOtpDisabledWithoutPhone() {
        openDomain(.ecommerce)
        signInWhenEnabled()
        waitFor(field("Phone number"))
        XCTAssertFalse(button("Send OTP").isEnabled)
    }

    func testOtpDemoModeHintAndResendCountdown() {
        openDomain(.ecommerce)
        signInWhenEnabled()
        submitPhoneForOTP()
        waitFor(text("Twilio not configured — enter any 6 digits to demo"))
        waitFor(labelBeginsWith(.staticText, "Resend in"))
    }

    func testOtpSuccessShowsVerifiedAndContinue() {
        openDomain(.ecommerce)
        signInWhenEnabled()
        submitPhoneForOTP()
        enterOTP()
        waitFor(text("Verified successfully"))
        XCTAssertTrue(button("Continue to app").exists)
    }
}
