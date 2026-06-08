import Foundation

enum GameConstants {
    static let birdRadius: Double = 9
    static let birdXRatio: Double = 0.32
    static let pipeWidth: Double = 34
    static let minPipeSegmentHeight: Double = 52
    static let maxPipeSegmentHeight: Double = 66
    static let minPipeGapHeight: Double = 38
    static let pipeCapHeight: Double = 12
    static let pipeCapOverhang: Double = 5
    static let pipeTopInset: Double = 0
    static let pipeBottomInset: Double = 0
    static let pipeSpawnInterval: TimeInterval = 1.55
    static let maxFlapRiseGapRatio: Double = 0.58
    static let maxDeltaTime: TimeInterval = 1.0 / 20.0
    static let floorInset: Double = 2
    static let ceilingInset: Double = 2
    static let defaultSpeedMultiplier: Double = 1.0
    static let minSpeedMultiplier: Double = 0.6
    static let maxSpeedMultiplier: Double = 1.8
    static let crownSpeedSensitivity: Double = 0.7

    static let pipeOpeningFractions: [Double] = [0.40, 0.48, 0.56]
}

enum StorageKeys {
    static let highScore = "SpinBird.HighScore"
}
