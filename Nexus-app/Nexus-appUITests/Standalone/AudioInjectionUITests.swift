import XCTest

/// Standalone #5 Audio injection. BrowserStack cannot inject audio on iOS, so the app's audio screen is a
/// file picker; this test covers that picker.
final class AudioInjectionUITests: StandaloneUITestCase {

    func testAudioInjection() {
        openFeature(.audioInjection)
        waitFor(app.navigationBars.firstMatch)
        tap(button("Open audio file picker"))
        tap(app.buttons["Cancel"])
        waitFor(button("Open audio file picker"))
    }
}
