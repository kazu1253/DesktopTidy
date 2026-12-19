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
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
