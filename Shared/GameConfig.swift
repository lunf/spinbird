import Foundation

struct GameConfig: Codable, Equatable {
    var theme: Theme
    var birdSkin: BirdSkin
    var hapticsEnabled: Bool
    var difficulty: Difficulty
    var highScore: Int

    static let `default` = GameConfig(
        theme: .day,
        birdSkin: .yellow,
        hapticsEnabled: true,
        difficulty: .normal,
        highScore: 0
    )

    static let userDefaultsKey = "SpinBird.GameConfig"
    static let watchConnectivityKey = "gameConfig"

    func encodedData() -> Data? {
        try? JSONEncoder().encode(self)
    }

    static func decoded(from data: Data) -> GameConfig? {
        try? JSONDecoder().decode(GameConfig.self, from: data)
    }
}
