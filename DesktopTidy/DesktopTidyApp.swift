import SwiftUI

@main
struct DesktopTidyApp: App {
    @StateObject private var desktopVisibility = DesktopVisibilityController()

    var body: some Scene {
        MenuBarExtra {
            DesktopMenu(desktopVisibility: desktopVisibility)
        } label: {
            Image(systemName: desktopVisibility.isDesktopVisible ? "rectangle.grid.1x2" : "rectangle.slash")
                .accessibilityLabel(desktopVisibility.isDesktopVisible ? "デスクトップ項目を表示中" : "デスクトップ項目を非表示中")
        }
        .menuBarExtraStyle(.menu)
    }
}
