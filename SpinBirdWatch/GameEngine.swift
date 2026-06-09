import Foundation

struct GameEngine {
    private(set) var state = GameState()
    private(set) var config: GameConfig

    private var playSize: CGSize = .zero
    private var timeSincePipe: TimeInterval = 0
    private var nextPipeID: Int = 0
    private var random = PipeLayoutRandomizer(seed: GameEngine.makeRandomSeed())

    init(config: GameConfig = .default, randomSeed: UInt64? = nil) {
        self.config = config
        self.random = PipeLayoutRandomizer(seed: randomSeed ?? Self.makeRandomSeed())
        state.highScore = config.highScore
    }

    mutating func apply(config newConfig: GameConfig) {
        config = newConfig
        state.highScore = max(state.highScore, newConfig.highScore)
    }

    mutating func reset(size: CGSize, randomSeed: UInt64? = nil) {
        guard Self.isPlayableSize(size) else { return }

        playSize = size
        timeSincePipe = 0
        nextPipeID = 0
        random = PipeLayoutRandomizer(seed: randomSeed ?? Self.makeRandomSeed())
        state.phase = .ready
        state.score = 0
        state.pipes = []
        state.bird = Bird(
            x: max(40, size.width * GameConstants.birdXRatio),
            y: size.height * 0.48,
            velocityY: 0
        )
        let initialPipeX = random.nextDouble(in: (size.width * 0.62)...(size.width * 0.86))
        spawnPipe(x: initialPipeX)
    }

    mutating func startIfNeeded(size: CGSize) {
        guard Self.isPlayableSize(size) else { return }

        if shouldReset(for: size) {
            reset(size: size)
        }

        if state.phase == .ready {
            state.phase = .playing
        }
    }

    mutating func flap() {
        guard state.phase != .gameOver else { return }
        state.phase = .playing
        state.bird.velocityY = effectiveFlapImpulse()
    }

    mutating func adjustSpeed(by crownDelta: Double) {
        guard crownDelta != 0 else { return }

        let nextSpeed = state.speedMultiplier + crownDelta * GameConstants.crownSpeedSensitivity
        state.speedMultiplier = min(
            GameConstants.maxSpeedMultiplier,
            max(GameConstants.minSpeedMultiplier, nextSpeed)
        )
    }

    mutating func update(deltaTime rawDeltaTime: TimeInterval, size: CGSize) -> [GameEvent] {
        guard Self.isPlayableSize(size) else { return [] }

        if shouldReset(for: size) {
            reset(size: size)
        }

        guard state.phase == .playing else { return [] }

        let deltaTime = min(rawDeltaTime, GameConstants.maxDeltaTime) * state.speedMultiplier
        var events: [GameEvent] = []

        state.bird.velocityY += config.difficulty.gravity * deltaTime
        state.bird.y += state.bird.velocityY * deltaTime

        timeSincePipe += deltaTime
        if timeSincePipe >= GameConstants.pipeSpawnInterval {
            timeSincePipe = 0
            spawnPipe(x: playSize.width + 6)
        }

        for index in state.pipes.indices {
            state.pipes[index].x -= config.difficulty.pipeSpeed * deltaTime

            let pipeRightEdge = state.pipes[index].x + state.pipes[index].width
            if !state.pipes[index].hasScored && pipeRightEdge < state.bird.x {
                state.pipes[index].hasScored = true
                state.score += 1
                events.append(.scored(state.score))
            }
        }

        state.pipes.removeAll { $0.x + $0.width < -4 }

        if isColliding(size: size) {
            state.phase = .gameOver
            if state.score > state.highScore {
                state.highScore = state.score
                config.highScore = state.highScore
                events.append(.newHighScore(state.highScore))
            }
            events.append(.gameOver)
        }

        return events
    }

    private mutating func spawnPipe(x: Double) {
        guard playSize.width.isFinite,
              playSize.height.isFinite,
              playSize.width > 0,
              playSize.height > 0,
              GameConstants.pipeOpeningFractions.isEmpty == false else { return }

        let gapHeight = effectivePipeGapHeight()
        let fractionIndex = random.nextIndex(upperBound: GameConstants.pipeOpeningFractions.count)
        let desiredCenter = playSize.height * GameConstants.pipeOpeningFractions[fractionIndex]
        let minCenter = GameConstants.minPipeSegmentHeight + gapHeight / 2
        let maxCenter = max(minCenter, playSize.height - GameConstants.minPipeSegmentHeight - gapHeight / 2)
        let gapCenter = min(maxCenter, max(minCenter, desiredCenter))

        state.pipes.append(
            Pipe(
                id: nextPipeID,
                x: x,
                gapCenterY: gapCenter,
                gapHeight: gapHeight
            )
        )
        nextPipeID += 1
    }

    private func shouldReset(for size: CGSize) -> Bool {
        guard state.bird.x != 0 else { return true }
        guard Self.isPlayableSize(playSize) else { return true }

        let widthDelta = abs(size.width - playSize.width)
        let heightDelta = abs(size.height - playSize.height)
        return widthDelta > 4 || heightDelta > 4
    }

    private func isColliding(size: CGSize) -> Bool {
        let birdFrame = state.bird.frame
        if birdFrame.minY <= GameConstants.ceilingInset ||
            birdFrame.maxY >= size.height - GameConstants.floorInset {
            return true
        }

        for pipe in state.pipes {
            if birdFrame.intersects(pipe.topRect(in: size)) || birdFrame.intersects(pipe.bottomRect(in: size)) {
                return true
            }
        }

        return false
    }

    private func effectiveFlapImpulse() -> Double {
        guard playSize.height > 0 else {
            return config.difficulty.flapImpulse
        }

        let gapHeight = effectivePipeGapHeight()
        let maxRise = max(8, gapHeight * GameConstants.maxFlapRiseGapRatio)
        let cappedImpulse = sqrt(2 * config.difficulty.gravity * maxRise)
        return -min(abs(config.difficulty.flapImpulse), cappedImpulse)
    }

    private func effectivePipeGapHeight() -> Double {
        guard playSize.height.isFinite, playSize.height > 0 else {
            return GameConstants.minPipeGapHeight
        }

        let usableHeight = max(GameConstants.minPipeGapHeight, playSize.height)
        let segmentHeight = min(GameConstants.minPipeSegmentHeight, max(10, usableHeight * 0.25))
        let maxGapHeight = max(
            GameConstants.minPipeGapHeight,
            usableHeight - segmentHeight * 2
        )
        let screenScaledGap = max(GameConstants.minPipeGapHeight, usableHeight * 0.34)
        return min(config.difficulty.pipeGap, screenScaledGap, maxGapHeight)
    }

    private static func makeRandomSeed() -> UInt64 {
        UInt64.random(in: UInt64.min...UInt64.max)
    }

    private static func isPlayableSize(_ size: CGSize) -> Bool {
        size.width.isFinite &&
            size.height.isFinite &&
            size.width >= 40 &&
            size.height >= 40
    }
}

private struct PipeLayoutRandomizer {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func nextIndex(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }

        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int(state % UInt64(upperBound))
    }

    mutating func nextDouble(in range: ClosedRange<Double>) -> Double {
        guard range.lowerBound.isFinite, range.upperBound.isFinite else {
            return range.lowerBound
        }

        state = state &* 6364136223846793005 &+ 1442695040888963407
        let unit = Double(state >> 11) / Double(1 << 53)
        return range.lowerBound + (range.upperBound - range.lowerBound) * unit
    }
}

enum GameEvent: Equatable {
    case scored(Int)
    case newHighScore(Int)
    case gameOver
}
