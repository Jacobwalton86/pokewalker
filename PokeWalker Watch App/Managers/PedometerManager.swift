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

    func stopTracking() {
        pedometer.stopUpdates()
    }

    func restartSession(from newDate: Date) {
        stopTracking()
        sessionSteps = 0
        startTracking(from: newDate)
    }
}
