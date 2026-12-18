import Foundation

struct HoldTimerState {
    static let threshold: TimeInterval = 1.0

    private(set) var isHolding = false
    private(set) var progress: Double = 0
    private(set) var didFire = false
    private var startedAt: TimeInterval?

    mutating func begin(at now: TimeInterval) {
        if isHolding { return }
        isHolding = true
        didFire = false
        progress = 0
        startedAt = now
    }

    mutating func update(at now: TimeInterval) -> Bool {
        guard isHolding, let startedAt else { return false }
        progress = min(1, max(0, (now - startedAt) / Self.threshold))
        if progress >= 1 && !didFire {
            didFire = true
            return true
        }
        return false
    }

    mutating func cancel() {
        isHolding = false
        didFire = false
        progress = 0
        startedAt = nil
    }
}
