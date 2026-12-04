import XCTest

/// Standalone #10 Push notifications.
final class PushNotificationsUITests: StandaloneUITestCase {

    func testPushNotifications() {
        openFeature(.push)
        assertVisible(["Notification Permission", "Delay"])

        let allow = button("Allow notifications")
        if allow.waitForExistence(timeout: 3) {
            allow.tap()
            respondToSystemAlert(button: "Allow")
        }
        waitFor(text("Notifications are enabled"))

        enter("Test Title", into: app.textFields["Title, Notification title"])
        enter("Test Body", into: app.textFields["Body, Notification body"])
        tap(button("Schedule notification"))

        waitFor(text("Notification scheduled in 5s"))
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "scheduled (1)")).firstMatch)
        waitFor(text("Test Title: Test Body, pending"))
        // Delivery flips the row from pending to sent after the 5s delay.
        waitFor(text("Test Title: Test Body, sent"))
    }
}
