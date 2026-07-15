import AppKit
import Foundation

@MainActor
final class AppModel: NSObject, ObservableObject {
    let timerEngine: TimerEngine
    let launchAtLoginManager: LaunchAtLoginManager

    private let overlayController: BreakOverlayController
    private let notificationService: NotificationService
    private var isCleanedUp = false

    override init() {
        SettingsKeys.registerDefaults()

        timerEngine = TimerEngine()
        launchAtLoginManager = LaunchAtLoginManager()
        overlayController = BreakOverlayController()
        notificationService = NotificationService()

        super.init()

        timerEngine.onPhaseChange = { [weak self] phase in
            self?.handlePhaseChange(phase)
        }

        let workspaceCenter = NSWorkspace.shared.notificationCenter
        workspaceCenter.addObserver(
            self,
            selector: #selector(workspaceWillSleep),
            name: NSWorkspace.willSleepNotification,
            object: nil
        )
        workspaceCenter.addObserver(
            self,
            selector: #selector(workspaceDidWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillTerminate),
            name: NSApplication.willTerminateNotification,
            object: nil
        )

        notificationService.requestAuthorizationIfNeeded()
    }

    func quit() {
        cleanUp()
        NSApp.terminate(nil)
    }

    func cleanUp() {
        guard !isCleanedUp else { return }
        isCleanedUp = true
        timerEngine.stop()
        overlayController.hide()
        notificationService.cleanUp()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        NotificationCenter.default.removeObserver(self)
    }

    private func handlePhaseChange(_ phase: SessionPhase) {
        switch phase {
        case .break:
            overlayController.show(engine: timerEngine)
            notificationService.notifyBreakStarted(
                soundEnabled: UserDefaults.standard.bool(forKey: SettingsKeys.soundEnabled)
            )
        case .focus, .paused:
            overlayController.hide()
        }
    }

    @objc private func workspaceWillSleep() {
        overlayController.hide()
    }

    @objc private func workspaceDidWake() {
        timerEngine.handleWake()
    }

    @objc private func applicationWillTerminate() {
        cleanUp()
    }
}
