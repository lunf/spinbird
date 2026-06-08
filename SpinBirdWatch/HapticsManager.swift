import WatchKit

struct HapticsManager {
    var isEnabled: Bool

    func play(for event: GameEvent) {
        guard isEnabled else { return }

        switch event {
        case .scored:
            WKInterfaceDevice.current().play(.success)
        case .collision:
            WKInterfaceDevice.current().play(.failure)
        case .gameOver:
            WKInterfaceDevice.current().play(.notification)
        }
    }
}
