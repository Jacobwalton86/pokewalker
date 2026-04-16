import Foundation
import CoreMotion
import Combine

@MainActor
final class PedometerManager: ObservableObject {

    @Published var sessionSteps: Int = 0
    @Published var isAvailable: Bool = false

    private let pedometer = CMPedometer()
    private var sessionStartDate: Date = Calendar.current.startOfDay(for: Date())
    // Incremented on every startTracking call. Callbacks from a previous session
    // capture the old value and are silently dropped when they arrive late.
    private var currentSessionID: Int = 0

    // MARK: - Public API

    func startTracking(from startDate: Date) {
        sessionStartDate = startDate
        currentSessionID &+= 1
        let capturedID = currentSessionID
        isAvailable = CMPedometer.isStepCountingAvailable()
        guard isAvailable else { return }
        pedometer.stopUpdates()
        subscribe(pedometer: pedometer, from: startDate, sessionID: capturedID)
    }

    func stopTracking() {
        // Invalidate the current session so any in-flight callbacks are dropped.
        currentSessionID &+= 1
        pedometer.stopUpdates()
    }

    func restartSession(from newDate: Date) {
        stopTracking()
        sessionSteps = 0
        startTracking(from: newDate)
    }

    // MARK: - Private

    // nonisolated is required here: closures created inside a @MainActor method that
    // capture [weak self] are inferred as @MainActor by Swift 6 strict concurrency.
    // CoreMotion delivers callbacks on its own background queue, so a @MainActor
    // closure would trigger _dispatch_assert_queue_fail and crash on device.
    // By moving subscriptions into a nonisolated method, the closures inherit
    // nonisolated context and Swift does not insert the main-actor assertion.
    // The actual state mutation is still safely hopped to @MainActor via Task.
    nonisolated private func subscribe(pedometer: CMPedometer, from startDate: Date, sessionID: Int) {
        // First: snapshot current total since session start
        pedometer.queryPedometerData(from: startDate, to: Date()) { [weak self] data, _ in
            guard let steps = data?.numberOfSteps.intValue else { return }
            Task { @MainActor [weak self] in
                guard self?.currentSessionID == sessionID else { return }
                self?.sessionSteps = steps
            }
        }

        // Then subscribe for live updates
        pedometer.startUpdates(from: startDate) { [weak self] data, _ in
            guard let steps = data?.numberOfSteps.intValue else { return }
            Task { @MainActor [weak self] in
                guard self?.currentSessionID == sessionID else { return }
                self?.sessionSteps = steps
            }
        }
    }
}
