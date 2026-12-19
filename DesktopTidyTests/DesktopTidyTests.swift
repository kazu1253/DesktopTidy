import Testing
@testable import DesktopTidy

@MainActor
struct DesktopTidyTests {
    @Test func readsInitialVisibility() {
        let controller = DesktopVisibilityController(readVisibility: { false }, updateVisibility: { _ in .success() })
        #expect(!controller.isDesktopVisible)
    }

    @Test func schedulesAndCancelsRestore() async throws {
        let controller = DesktopVisibilityController(readVisibility: { true }, updateVisibility: { _ in .success() })
        controller.hideDesktop(timerDuration: 600)

        try await waitUntil { controller.timerEndDate != nil }
        #expect(!controller.isDesktopVisible)
        controller.cancelTimer()
        #expect(controller.timerEndDate == nil)
        #expect(!controller.isDesktopVisible)
    }

    @Test func automaticallyRestoresVisibility() async throws {
        let controller = DesktopVisibilityController(readVisibility: { true }, updateVisibility: { _ in .success() })
        controller.hideDesktop(timerDuration: 0.05)

        try await waitUntil { controller.isDesktopVisible && !controller.isWorking }
        #expect(controller.timerEndDate == nil)
    }

    @Test func reportsFailedUpdateWithoutStartingTimer() async throws {
        let controller = DesktopVisibilityController(
            readVisibility: { true },
            updateVisibility: { _ in .failure("Finder update failed") }
        )
        controller.hideDesktop(timerDuration: 600)

        try await waitUntil { !controller.isWorking }
        #expect(controller.errorMessage == "Finder update failed")
        #expect(controller.isDesktopVisible)
        #expect(controller.timerEndDate == nil)
    }

    private func waitUntil(_ predicate: () -> Bool) async throws {
        let clock = ContinuousClock()
        let deadline = clock.now + .seconds(5)
        while !predicate(), clock.now < deadline {
            try await clock.sleep(for: .milliseconds(10))
        }
        try #require(predicate(), "The controller did not reach the expected state")
    }
}
