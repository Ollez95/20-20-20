import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKeys.focusDurationMinutes) private var focusDurationMinutes = 20
    @AppStorage(SettingsKeys.breakDurationSeconds) private var breakDurationSeconds = 20
    @AppStorage(SettingsKeys.soundEnabled) private var soundEnabled = true

    @ObservedObject var launchAtLoginManager: LaunchAtLoginManager

    var body: some View {
        Form {
            Section("Timing") {
                Stepper(value: $focusDurationMinutes, in: 1...120) {
                    LabeledContent("Focus duration") {
                        Text("\(focusDurationMinutes) min")
                            .monospacedDigit()
                    }
                }

                Stepper(value: $breakDurationSeconds, in: 5...300, step: 5) {
                    LabeledContent("Break duration") {
                        Text("\(breakDurationSeconds) sec")
                            .monospacedDigit()
                    }
                }

                Text("Timing changes apply to the next session. Use Restart to apply the focus duration immediately.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Alerts") {
                Toggle("Play a sound when a break begins", isOn: $soundEnabled)
            }

            Section("Startup") {
                Toggle(
                    "Launch 20-20-20 at login",
                    isOn: Binding(
                        get: { launchAtLoginManager.isEnabled },
                        set: { launchAtLoginManager.setEnabled($0) }
                    )
                )
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 460, height: 340)
        .onAppear {
            launchAtLoginManager.refreshStatus()
        }
        .alert(
            "Could Not Update Login Item",
            isPresented: Binding(
                get: { launchAtLoginManager.errorMessage != nil },
                set: { if !$0 { launchAtLoginManager.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                launchAtLoginManager.errorMessage = nil
            }
        } message: {
            Text(launchAtLoginManager.errorMessage ?? "Unknown error")
        }
    }
}
