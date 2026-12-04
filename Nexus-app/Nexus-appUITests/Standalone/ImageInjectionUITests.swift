import XCTest

/// Standalone #1 Image injection, driven through BrowserStackTestHelper.
/// scripts/browserstack_run.sh uploads sample-files/sample-image.jpg and writes its media id into the test
/// bundle (inject-image.txt); the test is skipped when that file is absent (runs outside BrowserStack).
final class ImageInjectionUITests: StandaloneUITestCase {

    func testImageInjection() throws {
        let imageName = injectImageName()
        try XCTSkipIf(imageName.isEmpty, "inject-image.txt is missing from the test bundle")

        openFeature(.imageInjection)
        waitFor(app.navigationBars["Image Injection"])
        waitFor(text("No image selected"))

        tap(button("Capture image with camera"))
        allowCameraIfPrompted()
        waitFor(app.buttons["PhotoCapture"])
        injectCameraImage(imageName)
        captureAndUsePhoto()

        // The camera sheet is dismissed and the app screen is back.
        waitFor(app.navigationBars["Image Injection"])
        waitFor(button("Capture image with camera"))
    }
}

extension StandaloneUITestCase {
    /// Media id for BrowserStackTestHelper, read from `inject-image.txt` in the test bundle ("" if absent).
    func injectImageName() -> String {
        guard let url = Bundle(for: StandaloneUITestCase.self).url(forResource: "inject-image", withExtension: "txt"),
              let value = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Leaves the system camera via its bottom-left "Cancel". The camera UI is not reliably exposed to
    /// element queries, so fall back to its on-screen position when the button is not found.
    func tapCameraCancel() {
        let cancel = app.buttons["Cancel"]
        if cancel.waitForExistence(timeout: 3) {
            cancel.tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.94)).tap()
        }
    }
}
