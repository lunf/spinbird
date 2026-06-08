enum GamePhase: Equatable {
    case ready
    case playing
    case gameOver
}

struct GameState: Equatable {
    var phase: GamePhase = .ready
    var bird: Bird = Bird(x: 0, y: 0, velocityY: 0)
    var pipes: [Pipe] = []
    var score: Int = 0
    var highScore: Int = 0
    var speedMultiplier: Double = GameConstants.defaultSpeedMultiplier
}
