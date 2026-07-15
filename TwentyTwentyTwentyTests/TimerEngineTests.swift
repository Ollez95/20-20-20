import XCTest
@testable import TwentyTwentyTwenty

@MainActor
final class TimerEngineTests: XCTestCase {
    private let startDate = Date(timeIntervalSince1970: 1_000)

    func testFocusDeadlineStartsBreak() {
        var now = startDate
        let engine = makeEngine(now: { now })

        now = startDate.addingTimeInterval(1_200)
        engine.tick(at: now)

        XCTAssertEqual(engine.phase, .break)
        XCTAssertEqual(engine.remainingDuration, 20, accuracy: 0.001)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(20))
    }

    func testBreakDeadlineStartsNewFocusSession() {
        var now = startDate
        let engine = makeEngine(now: { now })
        engine.beginBreak()

        now = startDate.addingTimeInterval(20)
        engine.tick(at: now)

        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.remainingDuration, 1_200, accuracy: 0.001)
    }

    func testPauseFreezesTimeAndResumeBuildsNewDeadline() {
        var now = startDate
        let engine = makeEngine(now: { now })

        now = startDate.addingTimeInterval(100)
        engine.pause()
        XCTAssertEqual(engine.phase, .paused(previous: .focus))
        XCTAssertEqual(engine.remainingDuration, 1_100, accuracy: 0.001)

        now = startDate.addingTimeInterval(600)
        engine.tick(at: now)
        XCTAssertEqual(engine.remainingDuration, 1_100, accuracy: 0.001)

        engine.resume()
        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(1_100))
    }

    func testRestartTakeBreakAndSkipBreak() {
        var now = startDate
        let engine = makeEngine(now: { now })

        now = startDate.addingTimeInterval(300)
        engine.restart()
        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(1_200))

        engine.beginBreak()
        XCTAssertEqual(engine.phase, .break)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(20))

        engine.skipBreak()
        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(1_200))
    }

    func testDelayedTickPerformsOnlyOneTransition() {
        var now = startDate
        let engine = makeEngine(
            now: { now },
            configuration: TimerConfiguration(focusDuration: 10, breakDuration: 5)
        )

        now = startDate.addingTimeInterval(100)
        engine.tick(at: now)

        XCTAssertEqual(engine.phase, .break)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(5))
    }

    func testWakeResetsToFullFocusSession() {
        var now = startDate
        let engine = makeEngine(now: { now })
        engine.beginBreak()

        now = startDate.addingTimeInterval(3_600)
        engine.handleWake()

        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.remainingDuration, 1_200, accuracy: 0.001)
        XCTAssertEqual(engine.endDate, now.addingTimeInterval(1_200))
    }

    func testUpdatedDurationsApplyToNextSession() {
        var now = startDate
        var configuration = TimerConfiguration(focusDuration: 1_200, breakDuration: 20)
        let engine = makeEngine(now: { now }, configuration: { configuration })

        configuration = TimerConfiguration(focusDuration: 1_800, breakDuration: 45)
        engine.beginBreak()
        XCTAssertEqual(engine.remainingDuration, 45, accuracy: 0.001)

        now = startDate.addingTimeInterval(45)
        engine.tick(at: now)
        XCTAssertEqual(engine.phase, .focus)
        XCTAssertEqual(engine.remainingDuration, 1_800, accuracy: 0.001)
    }

    private func makeEngine(
        now: @escaping () -> Date,
        configuration: TimerConfiguration = TimerConfiguration(
            focusDuration: 1_200,
            breakDuration: 20
        )
    ) -> TimerEngine {
        makeEngine(now: now, configuration: { configuration })
    }

    private func makeEngine(
        now: @escaping () -> Date,
        configuration: @escaping () -> TimerConfiguration
    ) -> TimerEngine {
        TimerEngine(
            nowProvider: now,
            configurationProvider: configuration,
            automaticallySchedulesTicks: false
        )
    }
}
