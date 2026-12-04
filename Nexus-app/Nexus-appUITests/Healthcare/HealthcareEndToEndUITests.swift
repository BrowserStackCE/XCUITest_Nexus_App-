import XCTest

/// Healthcare (CareNexus) end to end: home -> appointment + card payment + receipt -> records -> nearby -> profile -> sign out.
final class HealthcareEndToEndUITests: HealthcareUITestCase {

    /// Closes the share sheet via its Close button, or by swiping it down when iOS shows no Close button.
    private func dismissShareSheet() {
        let close = app.buttons["Close"]
        if close.waitForExistence(timeout: 5) {
            close.tap()
        } else {
            app.swipeDown(velocity: .fast)
        }
        waitFor(app.tabBars.firstMatch)
    }

    func testHealthcareEndToEnd() {
        // Patient home: sections, lab results, prescription and upcoming appointments.
        assertVisible(["Stay healthy today", "Upcoming Appointments", "Recent Lab Results", "Active Prescriptions"])
        assertVisible(["Complete Blood Count", "HbA1c"])
        XCTAssertTrue(labelBeginsWith(.any, "Metformin").exists || text("Metformin 500mg").exists)
        XCTAssertTrue(labelBeginsWith(.button, "Dr. Sarah Chen").exists)
        XCTAssertTrue(labelBeginsWith(.button, "Dr. Marcus Lee").exists)

        // Appointments: list, detail, pay with card, download the receipt.
        tapTab("Appointments")
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "upcoming")).firstMatch)
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@", "past")).firstMatch)
        tap(labelBeginsWith(.button, "Dr. Sarah Chen"))
        waitFor(text("Consultation Fee"))
        assertVisible(["Date", "Consultation Fee", "$150.00"])
        XCTAssertTrue(button("Pay with Apple Pay").exists)
        tap(button("Pay with card"))
        waitFor(text("Payment Confirmed"))
        XCTAssertTrue(text("Paid via Card").exists)
        tap(button("Download receipt as PDF"))
        dismissShareSheet()

        // Records: list, download share sheet, upload picker.
        tapTab("Records")
        assertVisible(["MY RECORDS", "Blood Test Results", "Annual Physical", "Vaccination Record"])
        tap(button("Download Blood Test Results"))
        waitFor(text("HealthRecord"))
        dismissShareSheet()
        tap(button("Upload a medical record file"))
        waitFor(button("Cancel"))
        tap(button("Cancel"))

        // Nearby providers: static sample list stays after locating.
        tapTab("Nearby")
        waitFor(button("Find nearby providers"))
        assertVisible(["NEARBY PROVIDERS", "Downtown Urgent Care", "City General Hospital", "Wellness Pharmacy"])
        tap(button("Find nearby providers"))
        allowLocationIfPrompted()
        assertVisible(["Downtown Urgent Care"])

        // Profile and sign out.
        tapTab("Profile")
        assertVisible([NexusData.email])
        tap(button("Sign Out"))
        waitFor(button("Sign In"))
    }
}
