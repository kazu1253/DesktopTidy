import AppKit
import Combine
import ServiceManagement
import SwiftUI

struct DesktopMenu: View {
    @ObservedObject var desktopVisibility: DesktopVisibilityController

    var body: some View {
        Group {
            Text("現在: \(desktopVisibility.isDesktopVisible ? "表示中" : "非表示")")

            if desktopVisibility.isDesktopVisible {
                Menu("デスクトップ項目を隠す") {
                    Button("タイマーなし") {
                        desktopVisibility.hideDesktop(timerDuration: nil)
                    }
                    Divider()
                    Button("10分後に再表示") {
                        desktopVisibility.hideDesktop(timerDuration: 10 * 60)
                    }
                    Button("30分後に再表示") {
                        desktopVisibility.hideDesktop(timerDuration: 30 * 60)
                    }
                    Button("60分後に再表示") {
                        desktopVisibility.hideDesktop(timerDuration: 60 * 60)
                    }
                }
                .disabled(desktopVisibility.isWorking)
            } else {
                Button("デスクトップ項目を表示する") {
                    desktopVisibility.setDesktopVisible(true)
                }
                .disabled(desktopVisibility.isWorking)
            }

            if let timerEndDate = desktopVisibility.timerEndDate {
                Text("再表示予定: \(timerEndDate.formatted(date: .omitted, time: .shortened))")
                Button("再表示タイマーを取り消す") {
                    desktopVisibility.cancelTimer()
                }
                .disabled(desktopVisibility.isWorking)
            }

            Button("状態を更新") {
                desktopVisibility.refresh()
            }
            .disabled(desktopVisibility.isWorking)

            if desktopVisibility.isWorking {
                Text("Finderを更新中…")
            }

            if let errorMessage = desktopVisibility.errorMessage {
                Divider()
                Text(errorMessage)
                    .foregroundStyle(.red)
            }

            Divider()

            Toggle("ログイン時にDesktopTidyを起動", isOn: loginItemBinding)
                .disabled(desktopVisibility.isWorking)

            Divider()

            Button("DesktopTidyを終了") {
                NSApplication.shared.terminate(nil)
            }
        }
        .onAppear {
            desktopVisibility.refreshLoginItemStatus()
        }
    }

    private var loginItemBinding: Binding<Bool> {
        Binding(
            get: { desktopVisibility.loginItemEnabled },
            set: { desktopVisibility.setLoginItemEnabled($0) }
        )
    }
}

@MainActor
final class DesktopVisibilityController: ObservableObject {
    @Published private(set) var isDesktopVisible = true
    @Published private(set) var isWorking = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var timerEndDate: Date?
    @Published private(set) var loginItemEnabled = false

    private let readVisibility: @Sendable () -> Bool
    private let updateVisibility: @Sendable (Bool) -> CommandResult
    private var timerTask: Task<Void, Never>?

    init(
        readVisibility: @escaping @Sendable () -> Bool = DesktopVisibilityController.readDesktopVisibility,
        updateVisibility: @escaping @Sendable (Bool) -> CommandResult = DesktopVisibilityController.updateDesktopVisibility
    ) {
        self.readVisibility = readVisibility
        self.updateVisibility = updateVisibility
        refresh()
        refreshLoginItemStatus()
    }

    deinit {
        timerTask?.cancel()
    }

    func refresh() {
        guard !isWorking else { return }
        isDesktopVisible = readVisibility()
        errorMessage = nil
    }

    func hideDesktop(timerDuration: TimeInterval?) {
        cancelTimer()

        setDesktopVisible(false) { [weak self] succeeded in
            guard succeeded, let timerDuration else { return }
            self?.startTimer(after: timerDuration)
        }
    }

    func setDesktopVisible(_ visible: Bool, completion: @escaping @MainActor (Bool) -> Void = { _ in }) {
        guard !isWorking else { return }
        isWorking = true
        errorMessage = nil

        Task { [weak self, updateVisibility] in
            let result = await Task.detached(priority: .userInitiated) {
                updateVisibility(visible)
            }.value

            guard let self else { return }
            self.isWorking = false

            switch result {
            case .success:
                self.isDesktopVisible = visible
                if visible {
                    self.cancelTimer()
                }
                completion(true)
            case .failure(let message):
                self.errorMessage = message
                self.isDesktopVisible = self.readVisibility()
                completion(false)
            }
        }
    }

    func cancelTimer() {
        timerTask?.cancel()
        timerTask = nil
        timerEndDate = nil
    }

    func refreshLoginItemStatus() {
        loginItemEnabled = SMAppService.mainApp.status == .enabled
    }

    func setLoginItemEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refreshLoginItemStatus()
        } catch {
            refreshLoginItemStatus()
            errorMessage = "ログイン時起動を変更できませんでした。DesktopTidyを「アプリケーション」フォルダーへ移してから、もう一度試してください。"
        }
    }

    private func startTimer(after duration: TimeInterval) {
        timerEndDate = Date().addingTimeInterval(duration)
        timerTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.setDesktopVisible(true)
        }
    }

    private nonisolated static func readDesktopVisibility() -> Bool {
        guard case .success(let output) = runCommand("/usr/bin/defaults", arguments: ["read", "com.apple.finder", "CreateDesktop"]) else {
            return true
        }
        return output.trimmingCharacters(in: .whitespacesAndNewlines) != "0"
    }

    private nonisolated static func updateDesktopVisibility(to visible: Bool) -> CommandResult {
        let value = visible ? "true" : "false"

        guard case .success = runCommand("/usr/bin/defaults", arguments: ["write", "com.apple.finder", "CreateDesktop", "-bool", value]) else {
            return .failure("表示設定を変更できませんでした。アプリの権限を確認して、もう一度試してください。")
        }

        guard readDesktopVisibility() == visible else {
            return .failure("Finderの表示設定を確認できませんでした。メニューの「状態を更新」を試してください。")
        }

        switch runCommand("/usr/bin/killall", arguments: ["Finder"]) {
        case .success:
            Thread.sleep(forTimeInterval: 0.3)
            return .success()
        case .failure:
            return .failure("表示設定は変更しましたが、Finderを更新できませんでした。Finderを手動で再起動して確認してください。")
        }
    }

    private nonisolated static func runCommand(_ executable: String, arguments: [String]) -> CommandResult {
        let process = Process()
        let outputPipe = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = outputPipe
        process.standardError = outputPipe

        do {
            try process.run()
            process.waitUntilExit()
            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(decoding: outputData, as: UTF8.self)
            return process.terminationStatus == 0 ? .success(output) : .failure(output)
        } catch {
            return .failure(error.localizedDescription)
        }
    }
}

nonisolated enum CommandResult: Sendable {
    case success(String = "")
    case failure(String)
}
