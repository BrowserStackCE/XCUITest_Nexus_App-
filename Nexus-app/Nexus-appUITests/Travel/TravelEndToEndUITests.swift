import XCTest

/// Travel (TripNexus) end to end: home -> flight search + booking -> hotel search + booking -> trips -> profile.
final class TravelEndToEndUITests: NexusUITestCase {

    override func setUpWithError() throws {
        try super.setUpWithError()
        login(domain: .travel)
        waitFor(text("Upcoming Trips"))
    }

    private func searchFlights(to destination: String) {
        tapTab("Search")
        tap(labelBeginsWith(.button, "Use current location"))
        enter(destination, into: field("To"))
        dismissKeyboard()
        tap(button("Search flights"))
    }

    private func searchHotels(in destination: String) {
        tapTab("Search")
        tap(app.buttons["Hotels"])
        enter(destination, into: field("Destination"))
        dismissKeyboard()
        tap(button("Search hotels"))
    }

    private func dismissKeyboard() {
        let returnKey = app.keyboards.buttons["Return"]
        if returnKey.waitForExistence(timeout: 3) { returnKey.tap() }
    }

    func testTravelEndToEnd() {
        // Home: greeting, categories, sample trips and the tab bar.
        assertVisible(["Hello, Test", "Upcoming Trips", "Hot Deals"])
        for category in ["Flights", "Hotels", "Cars", "Trains"] {
            XCTAssertTrue(app.staticTexts[category].exists || app.buttons[category].exists, "Missing category \(category)")
        }
        waitFor(labelBeginsWith(.button, "Tokyo, Sep 12"))
        waitFor(labelBeginsWith(.button, "Lisbon, Oct 3"))
        for tab in ["Home", "Search", "Trips", "Profile"] {
            XCTAssertTrue(app.tabBars.buttons[tab].waitForExistence(timeout: timeout), "Missing tab \(tab)")
        }

        // Flights: results, detail and booking with a card.
        searchFlights(to: "Tokyo")
        waitFor(labelBeginsWith(.staticText, "3 flights found"))
        for airline in ["ANA", "Japan Airlines", "United"] {
            waitFor(labelBeginsWith(.button, "\(airline), "))
        }
        tap(labelBeginsWith(.button, "ANA, "))
        assertVisible(["Airline", "Stops", "Duration", "Price"])
        waitFor(button("Pay with Apple Pay"))
        tap(button("Pay with card"))
        waitFor(text("Flight Booked!"))
        waitFor(text("Your flight to Tokyo is confirmed."))
        waitFor(text("Paid via Card"))
        waitFor(button("Download receipt as PDF"))

        // Hotels: results, detail and booking with a card.
        searchHotels(in: "Tokyo")
        waitFor(labelBeginsWith(.staticText, "3 hotels found"))
        for hotel in ["Grand Tokyo Hotel", "Tokyo Boutique Inn", "Tokyo Budget Stay"] {
            waitFor(labelBeginsWith(.button, "\(hotel), "))
        }
        tap(labelBeginsWith(.button, "Grand Tokyo Hotel, "))
        assertVisible(["Rating", "Reviews", "Per night", "Amenities"])
        waitFor(button("Pay with Apple Pay"))
        tap(button("Pay with card"))
        waitFor(text("Hotel Booked!"))
        waitFor(text("Your stay at Grand Tokyo Hotel is confirmed."))
        waitFor(text("Paid via Card"))

        // Trips: sample trips, the new booking and a trip detail.
        tapTab("Trips")
        assertVisible(["SAMPLE TRIPS", "MY BOOKINGS"])
        waitFor(labelBeginsWith(.button, "Tokyo, Sep 12"))
        waitFor(labelBeginsWith(.button, "San Francisco, Nov 20"))
        waitFor(labelBeginsWith(.staticText, "ANA"))
        tap(labelBeginsWith(.button, "Lisbon, Oct 3"))
        assertVisible(["Dates", "Type", "Status", "Total"])
        waitFor(text("Upcoming"))
        goBack()

        // Profile.
        tapTab("Profile")
        waitFor(text(NexusData.email))
        waitFor(button("Sign Out"))
    }
}
