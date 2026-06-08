import Foundation

@MainActor
final class WatchInputController: ObservableObject {
    @Published var crownValue: Double = 0
    private var previousCrownValue: Double = 0

    func consumeCrownDelta() -> Double {
        let delta = crownValue - previousCrownValue
        previousCrownValue = crownValue

        guard abs(delta) > 0.01 else { return 0 }
        return delta
    }
}
