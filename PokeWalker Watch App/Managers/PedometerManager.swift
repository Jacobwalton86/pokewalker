import Foundation
import CoreMotion
import Combine

@MainActor
final class PedometerManager: ObservableObject {

    @Published var sessionSteps: Int = 0
    @Published var isAvailable: Bool = false

    private let pedometer = CMPedometer()
    private var sessionStartDate: Date = Calendar.current.startOfDay(for: Date())

    // MARK: - Public API

    func startTracking(from startDate: Date) {
        sessionStartDate = startDate
        isAvailable = CMPedometer.isStepCountingAvailable()
        guard isAvailable else { return }
        pedometer.stopUpdates()
        subscribe(pedometer: pedometer, from: startDate)
    }

    func stopTracking() {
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
    nonisolated private func subscribe(pedometer: CMPedometer, from startDate: Date) {
        // First: snapshot current total since session start
        pedometer.queryPedometerData(from: startDate, to: Date()) { [weak self] data, _ in
            guard let steps = data?.numberOfSteps.intValue else { return }
            Task { @MainActor [weak self] in self?.sessionSteps = steps }
        }

        // Then subscribe for live updates
        pedometer.startUpdates(from: startDate) { [weak self] data, _ in
            guard let steps = data?.numberOfSteps.intValue else { return }
            Task { @MainActor [weak self] in self?.sessionSteps = steps }
        }
    }
}
