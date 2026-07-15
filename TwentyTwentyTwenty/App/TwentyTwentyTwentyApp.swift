import AppKit
import SwiftUI

@main
@MainActor
struct TwentyTwentyTwentyApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(
                engine: model.timerEngine,
                openSettings: openSettings,
                quit: model.quit
            )
        } label: {
            MenuBarLabel(engine: model.timerEngine)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(launchAtLoginManager: model.launchAtLoginManager)
        }
    }

    private func openSettings() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private struct MenuBarLabel: View {
    @ObservedObject var engine: TimerEngine

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "eye")
            Text(engine.menuBarText)
                .monospacedDigit()
        }
    }
}
