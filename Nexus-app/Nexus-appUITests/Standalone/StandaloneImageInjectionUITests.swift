import XCTest

/// Standalone #1 Image injection. The run enables camera media injection, so the shutter
/// captures the injected sample image (sample-files/sample-image.jpg).
final class StandaloneImageInjectionUITests: StandaloneUITestCase {

    func testImageInjection_CaptureInjectedImageWithCamera() {
        openFeature(.imageInjection)
        waitFor(app.navigationBars["Image Injection"])
        waitFor(text("No image selected"))

        tap(button("Capture image with camera"))
        allowCameraIfPrompted()
        waitFor(app.buttons["PhotoCapture"])
        captureAndUsePhoto()

        // Camera sheet is dismissed and the app screen is back.
        waitFor(app.navigationBars["Image Injection"])
        waitFor(button("Capture image with camera"))
    }

    func testImageInjection_RetakeReturnsToCamera() {
        openFeature(.imageInjection)
        tap(button("Capture image with camera"))
        allowCameraIfPrompted()
        tap(app.buttons["PhotoCapture"])
        tap(app.buttons["Retake"])
        // Back on the live camera: the shutter is available again; leave via the camera's Cancel.
        waitFor(app.buttons["PhotoCapture"])
        tapCameraCancel()
        waitFor(app.navigationBars["Image Injection"])
    }

    func testImageInjection_GalleryPickerOpensAndCancels() {
        openFeature(.imageInjection)
        tap(button("Choose image from photo gallery"))
        waitFor(app.navigationBars["Photos"])
        tap(app.buttons["Cancel"])
        waitFor(text("No image selected"))
    }
}

extension StandaloneUITestCase {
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
