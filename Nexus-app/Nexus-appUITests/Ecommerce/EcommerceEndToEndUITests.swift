import XCTest

/// E-commerce (ShopNexus) end to end: browse -> search -> product -> cart -> checkout -> order -> history -> profile -> sign out.
final class EcommerceEndToEndUITests: EcommerceUITestCase {

    func testEcommerceEndToEnd() {
        // Shop home: greeting, featured products and the IP-driven deals banner.
        assertVisible(["Hello, Test", "Featured"])
        XCTAssertTrue(button("Wireless Headphones, $79.99").exists)
        XCTAssertTrue(button("Smart Watch, $149.00").exists)
        waitFor(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Deals in'")).firstMatch)

        // Category filters.
        tap(button("Electronics"))
        waitFor(button("Wireless Headphones, $79.99"))
        XCTAssertFalse(button("Running Shoes, $64.50").exists)
        tap(button("Sports"))
        waitFor(button("Running Shoes, $64.50"))
        XCTAssertFalse(button("Smart Watch, $149.00").exists)
        tap(button("All"))
        waitFor(button("Wireless Headphones, $79.99"))

        // Search: results, then the no-results state.
        tapTab("Search")
        waitFor(text("Search for products"))
        let search = field("Search products")
        enter("Watch", into: search)
        waitFor(button("Smart Watch, $149.00"))
        tap(button("Clear search"))
        enter("zzzzz", into: search)
        waitFor(text("No results for: zzzzz"))
        tap(button("Clear search"))

        // Empty cart and empty order history before buying.
        tapTab("Cart")
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Your cart is empty'")).firstMatch)
        waitFor(app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Add items from the Shop'")).firstMatch)
        tapTab("Orders")
        waitFor(text("No orders yet"))

        // Product detail, add to cart, quantity changes recalculate the totals.
        tapTab("Shop")
        tap(button("Wireless Headphones, $79.99"))
        assertVisible(["$79.99", "Premium over-ear headphones with active noise cancellation."])
        XCTAssertTrue(text("(128)").exists)
        tap(button("Add to cart"))
        waitFor(button("Added to cart"))
        goBack()
        tapTab("Cart")
        assertVisible(["$79.99", "$6.40", "Free", "$86.39"])
        tap(app.buttons["Increment"])
        assertVisible(["$159.98", "$12.80", "$172.78"])
        tap(app.buttons["Decrement"])
        assertVisible(["$79.99", "$86.39"])

        // Checkout with a manual address and card payment.
        tap(button("Proceed to checkout"))
        waitFor(text("Delivery Address"))
        assertVisible(["Order Summary", "Free shipping applied!", "Payment"])
        XCTAssertTrue(button("Pay with Apple Pay").exists)
        fillManualAddress()
        tap(button("Pay with card"))
        waitFor(text("Order Placed!"))
        XCTAssertTrue(text("Paid via Card").exists)
        waitFor(app.staticTexts.matching(NSPredicate(format: "label MATCHES 'Order #[0-9A-Fa-f]{8}'")).firstMatch)
        assertVisible(["Delivery to"])
        tap(button("Download receipt as PDF"))
        closeShareSheet()

        // The order is now listed in order history and opens its receipt.
        tapTab("Orders")
        tap(labelBeginsWith(.button, "Order, "))
        waitFor(app.navigationBars["Receipt"])
        XCTAssertTrue(button("Download receipt as PDF").exists)
        goBack()

        // Profile and sign out.
        tapTab("Profile")
        assertVisible([NexusData.email, "SECURITY", "PREFERENCES"])
        tap(button("Change Password"))
        assertVisible(["This screen would connect to your auth backend."])
        goBack()
        tap(button("Sign Out"))
        waitFor(button("Sign In"))
    }
}
