import Foundation

enum SettingsKeys {
    static let focusDurationMinutes = "focusDurationMinutes"
    static let breakDurationSeconds = "breakDurationSeconds"
    static let soundEnabled = "soundEnabled"

    static func registerDefaults(in defaults: UserDefaults = .standard) {
        defaults.register(defaults: [
            focusDurationMinutes: 20,
            breakDurationSeconds: 20,
            soundEnabled: true
        ])
    }

    static func configuration(from defaults: UserDefaults = .standard) -> TimerConfiguration {
        TimerConfiguration(
            focusDuration: TimeInterval(
                min(max(defaults.integer(forKey: focusDurationMinutes), 1), 120) * 60
            ),
            breakDuration: TimeInterval(
                min(max(defaults.integer(forKey: breakDurationSeconds), 5), 300)
            )
        )
    }
}
