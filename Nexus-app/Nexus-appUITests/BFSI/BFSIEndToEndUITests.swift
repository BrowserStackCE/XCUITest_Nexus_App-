import XCTest

/// BFSI (DemoBank) end to end: dashboard -> account detail + statement -> ATM finder -> transfer (cancel, success,
/// insufficient funds) -> Apple Pay -> KYC -> profile -> sign out.
final class BFSIEndToEndUITests: BFSIUITestCase {

    func testBFSIEndToEnd() {
        // Dashboard: accounts, recent activity and the tab bar.
        assertVisible(["Welcome back,"])
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "accounts")).firstMatch)
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "recent activity")).firstMatch)
        for account in ["Everyday Checking", "Savings", "Credit Card", "Investment"] {
            waitFor(labelBeginsWith(.button, "\(account), xxxx"))
        }
        for tab in ["Transfer", "KYC", "Profile"] {
            XCTAssertTrue(app.tabBars.buttons[tab].waitForExistence(timeout: timeout), "Missing tab \(tab)")
        }

        // Account detail: balance actions, history and the PDF statement.
        tap(labelBeginsWith(.button, "Everyday Checking, xxxx"))
        assertVisible(["Account xxxx 3390", "Transaction History"])
        for action in ["Transfer", "Pay", "Statement"] {
            waitFor(button(action))
        }
        waitFor(text("Payroll Deposit"))
        waitFor(text("Whole Foods Market"))
        tap(button("Statement"))
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "statement period")).firstMatch)
        tap(button("Download Statement (PDF)"))
        closeShareSheet()
        goBack()
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "accounts")).firstMatch)

        // ATM finder.
        tap(button("Find ATMs near me"))
        respondToSystemAlert(button: "Allow While Using App")
        waitFor(text("ATMs Near You"))
        waitFor(button("Refresh ATMs"))
        waitFor(app.textFields["Search ATMs by name or address"])
        goBack()
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "accounts")).firstMatch)

        // Transfer: the form is disabled until complete and the credit card cannot be the source.
        tapTab("Transfer")
        waitFor(text("From Account"))
        XCTAssertFalse(button("Review Transfer").isEnabled)
        tap(button("Select an account"))
        waitFor(accountOption("Everyday Checking"))
        waitFor(accountOption("Savings"))
        waitFor(accountOption("Investment"))
        XCTAssertFalse(accountOption("Credit Card").exists)
        tap(accountOption("Everyday Checking"))
        enter("jane@example.com", into: field("Recipient"))
        enter("10", into: field("Transfer amount"))
        dismissKeyboardVia(field("Recipient"))

        // Cancel at the confirmation, then confirm and send.
        tap(button("Review Transfer"))
        waitFor(app.alerts["Confirm Transfer"])
        tap(app.alerts.buttons["Cancel"])
        XCTAssertFalse(app.alerts["Transfer Sent!"].exists)
        tap(button("Review Transfer"))
        waitFor(app.alerts["Confirm Transfer"])
        tap(app.alerts.buttons["Send"])
        waitFor(app.alerts["Transfer Sent!"])
        tap(app.alerts.buttons["Done"])
        waitFor(button("Select an account"))

        // A transfer over the balance fails with insufficient funds.
        selectAccount(picker: "Select an account", name: "Everyday Checking")
        enter("jane@example.com", into: field("Recipient"))
        enter("999999", into: field("Transfer amount"))
        dismissKeyboardVia(field("Recipient"))
        tap(button("Review Transfer"))
        tap(app.alerts.buttons["Send"])
        let failed = waitFor(app.alerts["Transfer Failed"])
        XCTAssertTrue(failed.staticTexts["Insufficient funds or invalid account. Please check your balance and try again."].exists)
        tap(app.alerts.buttons["OK"])

        // Apple Pay payment is completed and listed.
        tapTab("Pay")
        assertVisible(["Payment Details"])
        selectAccount(picker: "Select account", name: "Everyday Checking")
        enter("Coffee Shop", into: field("Merchant name"))
        enter("5", into: field("Payment amount"))
        dismissKeyboardVia(field("Merchant name"))
        tap(button("Buy with Apple Pay"))
        waitFor(app.alerts["Payment"])
        tap(app.alerts.buttons["OK"])
        waitFor(text("Recent Apple Pay"))
        waitFor(text("Coffee Shop"))
        waitFor(text("Completed"))

        // KYC: intro, liveness step and the system camera.
        tapTab("KYC")
        assertVisible([
            "Verify Your Identity",
            "We need to verify your identity to comply with KYC regulations.",
            "Your data is encrypted and secure",
        ])
        tap(button("Start Verification"))
        waitFor(text("Position your face in the circle"))
        tap(button("Open Front Camera"))
        respondToSystemAlert(button: "Allow")
        waitFor(app.buttons["Take Picture"])
        tap(app.buttons["Cancel"])
        waitFor(text("Position your face in the circle"))

        // Profile: security toggles, then sign out back to the login screen.
        tapTab("Profile")
        waitFor(text(NexusData.email))
        waitFor(app.buttons["changeProfilePicture"])
        waitFor(button("Change Password"))
        waitFor(app.buttons["sendAlertsButton"])
        XCTAssertTrue(app.switches["Face ID Sign-In"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.switches["Push Notifications"].exists)
        tap(button("Sign Out"))
        waitFor(button("Sign In"))
        waitFor(button("Sign in with Face ID"))
    }
}
