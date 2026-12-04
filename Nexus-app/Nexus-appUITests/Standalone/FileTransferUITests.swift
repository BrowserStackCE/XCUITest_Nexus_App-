import XCTest

/// Standalone #4 File upload & download: save the app's sample PDF to Files, then upload it from the picker.
final class FileTransferUITests: StandaloneUITestCase {

    func testFileTransfer() {
        openFeature(.fileTransfer)
        waitFor(app.navigationBars["File Upload / Download"])
        waitFor(text("No file selected"))

        // The picker can only see files saved to Files, so save the app's sample PDF first.
        tap(button("Download sample PDF"))
        let downloaded = app.alerts["File Downloaded ✓"]
        waitFor(downloaded)
        downloaded.buttons["Save to Files"].tap()
        tap(app.cells["Save to Files"])
        tap(app.buttons["Save"])
        // A previous run may have left the file behind: confirm the overwrite.
        let replace = app.alerts["Replace Existing Items?"].buttons["Replace"]
        if replace.waitForExistence(timeout: 3) { replace.tap() }
        waitFor(text("Downloaded: nexus_demo_info.pdf"))

        tap(button("Open file picker to upload"))
        // After saving, the picker opens in On My iPhone with the PDF at the top level.
        let file = app.cells["nexus_demo_info, pdf"]
        if !file.waitForExistence(timeout: 3) {
            tap(app.buttons["Browse"])
            let onMyPhone = app.cells["DOC.sidebar.item.On My iPhone"]
            if onMyPhone.waitForExistence(timeout: 3) { onMyPhone.tap() }
        }
        tap(file)

        waitFor(text("nexus_demo_info.pdf"))
        XCTAssertFalse(text("No file selected").exists)
    }
}
