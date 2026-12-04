import XCTest
import BrowserStackTestHelper

/// Standalone demo shared steps (no login required, PRD 3.7).
class StandaloneUITestCase: NexusUITestCase {

    override func setUpWithError() throws {
        try super.setUpWithError()
        openDomain(.standalone)
        waitFor(text("Network Status"))
    }

    func openFeature(_ feature: StandaloneFeature) {
        let row = button(feature.rawValue)
        if !row.waitForExistence(timeout: 3) { scrollUntilVisible(row) }
        tap(row)
    }

    /// Camera permission dialog ("Would Like to Access the Camera" with an "Allow" button).
    func allowCameraIfPrompted() {
        respondToSystemAlert(button: "Allow")
    }

    /// Microphone permission dialog shown after the camera one when recording video.
    func allowMicrophoneIfPrompted() {
        respondToSystemAlert(button: "Allow")
    }

    /// Waits until an element can actually be tapped (e.g. after a share sheet finishes dismissing).
    func waitUntilHittable(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let hittable = NSPredicate(format: "exists == true AND hittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: hittable, object: element)
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: timeout), .completed,
                       "Element never became hittable: \(element)", file: file, line: line)
    }

    /// Switches the camera feed to an image that was uploaded to the BrowserStack run (a media id such as
    /// "media://<id>" or "bs://<id>"), using BrowserStackTestHelper. Call it before the camera opens or
    /// while it is showing; it only works in a BrowserStack session with camera injection enabled.
    func injectCameraImage(_ imageName: String, file: StaticString = #filePath, line: UInt = #line) {
        let injector = InjectorFactory.createInstance()
        let done = expectation(description: "inject image \(imageName)")
        var response: TestHelperResponse?
        injector.injectImage(imageName: imageName) { result in
            response = result
            done.fulfill()
        }
        wait(for: [done], timeout: timeout)
        XCTAssertEqual(response?.isSuccess, true,
                       "Image injection failed: \(response?.statusCode ?? -1) \(response?.message ?? "no response")",
                       file: file, line: line)
    }

    /// Takes a photo in the system camera and confirms it. With camera media injection enabled for the
    /// run, the shutter captures the injected image from the BrowserStack run.
    func captureAndUsePhoto() {
        tap(app.buttons["PhotoCapture"])
        tap(app.buttons["Done"]) // "Use Photo"
    }

    /// Selects `fileLabel` (e.g. "nexus_demo_info, pdf") from On My iPhone > Chrome in the Files picker.
    /// The picker opens on Recents, so switch to Browse first.
    func pickFromFilesChromeFolder(_ fileLabel: String) {
        tap(app.buttons["Browse"])
        let chrome = app.cells["Chrome, Container"]
        if !chrome.waitForExistence(timeout: 5) {
            tap(app.cells["DOC.sidebar.item.On My iPhone"])
        }
        tap(chrome)
        tap(app.cells[fileLabel])
    }

    /// The app's own "Download sample PDF" then "Save to Files" flow puts a PDF in On My iPhone > Chrome,
    /// so the Files picker has a real file to upload (the app sandbox is not visible to the picker).
    func downloadAndSaveSamplePDF() {
        tap(button("Download sample PDF"))
        let downloaded = app.alerts["File Downloaded ✓"]
        waitFor(downloaded)
        downloaded.buttons["Save to Files"].tap()
        // Share sheet -> "Save to Files" -> save into the default folder (On My iPhone > Chrome).
        tap(app.cells["Save to Files"])
        tap(app.buttons["Save"])
        waitFor(text("Downloaded: nexus_demo_info.pdf"))
    }
}
