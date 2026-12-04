import XCTest

/// Standalone #5 Audio injection. BrowserStack cannot inject audio on iOS, so the app's audio screen is a
/// file picker; these tests cover that picker.
final class StandaloneAudioInjectionUITests: StandaloneUITestCase {

    func testAudioInjection_ScreenShowsAudioFilePicker() {
        openFeature(.audioInjection)
        waitFor(app.navigationBars.firstMatch)
        waitFor(button("Open audio file picker"))
    }

    func testAudioInjection_FilePickerOpensAndCancels() {
        openFeature(.audioInjection)
        tap(button("Open audio file picker"))
        tap(app.buttons["Cancel"])
        waitFor(button("Open audio file picker"))
    }
}
