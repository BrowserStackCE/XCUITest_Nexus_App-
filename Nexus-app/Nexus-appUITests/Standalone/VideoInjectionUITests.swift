import XCTest

/// Standalone #3 Video injection. The run enables camera media injection.
final class VideoInjectionUITests: StandaloneUITestCase {

    func testVideoInjection() {
        openFeature(.videoInjection)
        waitFor(app.navigationBars["Video Injection"])
        waitFor(text("No video selected"))

        tap(button("Record video with camera"))
        allowCameraIfPrompted()
        allowMicrophoneIfPrompted()

        // Start and stop recording with the shutter ("Record Video" -> "Stop Recording Video"), then confirm.
        tap(app.buttons["VideoCapture"])
        tap(app.buttons["VideoCapture"])
        tap(app.buttons["Done"]) // "Use Video"

        // The app now shows the video and offers to clear it.
        waitFor(button("Clear selected video"))
        XCTAssertFalse(text("No video selected").exists)

        tap(button("Clear selected video"))
        waitFor(text("No video selected"))
    }
}
