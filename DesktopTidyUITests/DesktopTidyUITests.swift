import XCTest

final class DesktopTidyUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testRunsWithoutOpeningAWindow() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.state == .runningBackground || app.state == .runningForeground)
        XCTAssertEqual(app.windows.count, 0)
    }

    @MainActor
    func testLaunchPerformance() {
        let app = XCUIApplication()
        let options = XCTMeasureOptions()
        options.invocationOptions = [.manuallyStart]

        measure(metrics: [XCTClockMetric()], options: options) {
            app.terminate()
            startMeasuring()
            app.launch()
            stopMeasuring()
        }
    }
}
