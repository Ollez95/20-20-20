import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var engine: TimerEngine
    let openSettings: () -> Void
    let quit: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text(engine.statusTitle)
                    .font(.headline)
                Text(engine.formattedRemainingTime)
                    .font(.system(size: 34, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                ProgressView(value: engine.progress)
                    .progressViewStyle(.linear)
                    .accessibilityLabel("Session progress")
            }

            HStack(spacing: 10) {
                primaryAction

                Button("Restart") {
                    engine.restart()
                }
            }
            .buttonStyle(.bordered)

            if engine.phase != .break {
                Button("Take Break Now") {
                    engine.beginBreak()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }

            Divider()

            HStack {
                Button("Settings…", action: openSettings)
                    .keyboardShortcut(",", modifiers: .command)

                Spacer()

                Button("Quit", action: quit)
                    .keyboardShortcut("q", modifiers: .command)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 290)
    }

    @ViewBuilder
    private var primaryAction: some View {
        switch engine.phase {
        case .focus:
            Button("Pause") {
                engine.pause()
            }
        case .break:
            Button("Skip Break") {
                engine.skipBreak()
            }
        case .paused:
            Button("Resume") {
                engine.resume()
            }
        }
    }
}
