import Foundation

enum ActiveSessionPhase: Equatable, Sendable {
    case focus
    case `break`
}

enum SessionPhase: Equatable, Sendable {
    case focus
    case `break`
    case paused(previous: ActiveSessionPhase)
}

struct TimerConfiguration: Equatable, Sendable {
    let focusDuration: TimeInterval
    let breakDuration: TimeInterval
}

@MainActor
final class TimerEngine: ObservableObject {
    @Published private(set) var phase: SessionPhase = .focus {
        didSet {
            guard phase != oldValue else { return }
            onPhaseChange?(phase)
        }
    }
    @Published private(set) var endDate: Date?
    @Published private(set) var remainingDuration: TimeInterval = 0
    @Published private(set) var progress: Double = 0

    var onPhaseChange: ((SessionPhase) -> Void)?

    private let nowProvider: () -> Date
    private let configurationProvider: () -> TimerConfiguration
    private var ticker: Timer?
    private var activeTotalDuration: TimeInterval = 0
    private var pausedRemainingDuration: TimeInterval = 0

    init(
        nowProvider: @escaping () -> Date = Date.init,
        configurationProvider: @escaping () -> TimerConfiguration = {
            SettingsKeys.configuration()
        },
        automaticallySchedulesTicks: Bool = true
    ) {
        self.nowProvider = nowProvider
        self.configurationProvider = configurationProvider
        startFocus(at: nowProvider())

        if automaticallySchedulesTicks {
            scheduleTicker()
        }
    }

    var menuBarText: String {
        switch phase {
        case .focus:
            formattedRemainingTime
        case .break:
            "REST \(formattedRemainingTime)"
        case .paused:
            "PAUSED"
        }
    }

    var formattedRemainingTime: String {
        let seconds = max(0, Int(ceil(remainingDuration)))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    var statusTitle: String {
        switch phase {
        case .focus:
            "Focus time"
        case .break:
            "Eye-rest break"
        case .paused(let previous):
            previous == .focus ? "Focus paused" : "Break paused"
        }
    }

    func tick() {
        tick(at: nowProvider())
    }

    func tick(at date: Date) {
        guard let endDate else { return }

        if date >= endDate {
            switch phase {
            case .focus:
                startBreak(at: date)
            case .break:
                startFocus(at: date)
            case .paused:
                break
            }
            return
        }

        updateDisplayedValues(at: date)
    }

    func pause() {
        guard let activePhase = phase.activePhase, let endDate else { return }

        pausedRemainingDuration = max(0, endDate.timeIntervalSince(nowProvider()))
        remainingDuration = pausedRemainingDuration
        self.endDate = nil
        phase = .paused(previous: activePhase)
    }

    func resume() {
        guard case .paused(let previous) = phase else { return }

        let date = nowProvider()
        endDate = date.addingTimeInterval(pausedRemainingDuration)
        phase = previous.sessionPhase
        updateDisplayedValues(at: date)
    }

    func restart() {
        startFocus(at: nowProvider())
    }

    func beginBreak() {
        startBreak(at: nowProvider())
    }

    func skipBreak() {
        guard phase.activePhase == .break else { return }
        startFocus(at: nowProvider())
    }

    func handleWake() {
        startFocus(at: nowProvider())
    }

    func stop() {
        ticker?.invalidate()
        ticker = nil
    }

    private func startFocus(at date: Date) {
        start(.focus, duration: configurationProvider().focusDuration, at: date)
    }

    private func startBreak(at date: Date) {
        start(.break, duration: configurationProvider().breakDuration, at: date)
    }

    private func start(_ activePhase: ActiveSessionPhase, duration: TimeInterval, at date: Date) {
        activeTotalDuration = max(duration, 1)
        pausedRemainingDuration = 0
        endDate = date.addingTimeInterval(activeTotalDuration)
        remainingDuration = activeTotalDuration
        progress = 0
        phase = activePhase.sessionPhase
    }

    private func updateDisplayedValues(at date: Date) {
        guard let endDate else { return }
        remainingDuration = max(0, endDate.timeIntervalSince(date))
        progress = min(max(1 - (remainingDuration / activeTotalDuration), 0), 1)
    }

    private func scheduleTicker() {
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }
}

private extension SessionPhase {
    var activePhase: ActiveSessionPhase? {
        switch self {
        case .focus:
            .focus
        case .break:
            .break
        case .paused(let previous):
            previous
        }
    }
}

private extension ActiveSessionPhase {
    var sessionPhase: SessionPhase {
        switch self {
        case .focus:
            .focus
        case .break:
            .break
        }
    }
}
