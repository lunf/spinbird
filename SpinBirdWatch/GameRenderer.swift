import SwiftUI

struct GameRenderer {
    let state: GameState
    let config: GameConfig
    let showsSpeed: Bool

    func draw(in context: GraphicsContext, size: CGSize) {
        drawBackground(in: context, size: size)
        drawPipes(in: context, size: size)
        drawBird(in: context)
        drawScore(in: context, size: size)

        if state.phase != .playing {
            drawOverlay(in: context, size: size)
        }

        if showsSpeed {
            drawSpeed(in: context, size: size)
        }
    }

    private func drawBackground(in context: GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        context.fill(
            Path(rect),
            with: .linearGradient(
                Gradient(colors: [config.theme.backgroundTop, config.theme.backgroundBottom]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )

        if config.theme == .space {
            for index in 0..<12 {
                let x = Double((index * 29) % max(Int(size.width), 1))
                let y = Double((index * 43) % max(Int(size.height), 1))
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)), with: .color(.white.opacity(0.75)))
            }
        }
    }

    private func drawPipes(in context: GraphicsContext, size: CGSize) {
        for pipe in state.pipes {
            let pipeTop = GameConstants.pipeTopInset
            let pipeBottom = max(pipeTop, size.height - GameConstants.pipeBottomInset)
            let top = Path(roundedRect: pipe.topRect(in: size), cornerRadius: 4)
            let bottom = Path(roundedRect: pipe.bottomRect(in: size), cornerRadius: 4)
            let capWidth = pipe.width + GameConstants.pipeCapOverhang * 2
            let topCapRect = CGRect(
                x: pipe.x - GameConstants.pipeCapOverhang,
                y: max(pipeTop, pipe.gapTop - GameConstants.pipeCapHeight),
                width: capWidth,
                height: GameConstants.pipeCapHeight
            )
            let bottomCapRect = CGRect(
                x: pipe.x - GameConstants.pipeCapOverhang,
                y: min(pipeBottom - GameConstants.pipeCapHeight, pipe.gapBottom),
                width: capWidth,
                height: GameConstants.pipeCapHeight
            )
            let topCap = Path(roundedRect: topCapRect, cornerRadius: 4)
            let bottomCap = Path(roundedRect: bottomCapRect, cornerRadius: 4)

            context.fill(top, with: .color(config.theme.pipeColor))
            context.fill(bottom, with: .color(config.theme.pipeColor))
            context.fill(topCap, with: .color(config.theme.pipeColor))
            context.fill(bottomCap, with: .color(config.theme.pipeColor))
            context.stroke(top, with: .color(config.theme.pipeShadowColor), lineWidth: 2)
            context.stroke(bottom, with: .color(config.theme.pipeShadowColor), lineWidth: 2)
            context.stroke(topCap, with: .color(config.theme.pipeShadowColor), lineWidth: 2)
            context.stroke(bottomCap, with: .color(config.theme.pipeShadowColor), lineWidth: 2)

            let highlightWidth: Double = 4
            let topHighlight = Path(
                roundedRect: CGRect(
                    x: pipe.x + 3,
                    y: pipeTop + 3,
                    width: highlightWidth,
                    height: max(0, pipe.gapTop - pipeTop - 6)
                ),
                cornerRadius: 2
            )
            let bottomHighlight = Path(
                roundedRect: CGRect(
                    x: pipe.x + 3,
                    y: min(pipeBottom, pipe.gapBottom + 3),
                    width: highlightWidth,
                    height: max(0, pipeBottom - pipe.gapBottom - 6)
                ),
                cornerRadius: 2
            )
            context.fill(topHighlight, with: .color(config.theme.pipeHighlightColor.opacity(0.85)))
            context.fill(bottomHighlight, with: .color(config.theme.pipeHighlightColor.opacity(0.85)))
        }
    }

    private func drawBird(in context: GraphicsContext) {
        let body = Path(ellipseIn: state.bird.frame)
        context.fill(body, with: .color(config.birdSkin.color))
        context.stroke(body, with: .color(.black.opacity(0.18)), lineWidth: 1)

        let eyeRect = CGRect(
            x: state.bird.x + state.bird.radius * 0.25,
            y: state.bird.y - state.bird.radius * 0.45,
            width: 3,
            height: 3
        )
        context.fill(Path(ellipseIn: eyeRect), with: .color(.black))

        var beak = Path()
        beak.move(to: CGPoint(x: state.bird.x + state.bird.radius * 0.86, y: state.bird.y - 2))
        beak.addLine(to: CGPoint(x: state.bird.x + state.bird.radius * 1.45, y: state.bird.y + 2))
        beak.addLine(to: CGPoint(x: state.bird.x + state.bird.radius * 0.86, y: state.bird.y + 5))
        beak.closeSubpath()
        context.fill(beak, with: .color(.orange))
    }

    private func drawScore(in context: GraphicsContext, size: CGSize) {
        let text = Text("\(state.score)")
            .font(.system(size: 24, weight: .black, design: .rounded))
            .foregroundStyle(.white)
        context.draw(text, at: CGPoint(x: size.width / 2, y: 22), anchor: .center)
    }

    private func drawSpeed(in context: GraphicsContext, size: CGSize) {
        let trackWidth = min(78, max(56, size.width * 0.42))
        let trackHeight: Double = 8
        let trackX = (size.width - trackWidth) / 2
        let trackY = max(18, size.height - 24)
        let normalizedSpeed = (
            state.speedMultiplier - GameConstants.minSpeedMultiplier
        ) / (
            GameConstants.maxSpeedMultiplier - GameConstants.minSpeedMultiplier
        )
        let clampedSpeed = min(1, max(0, normalizedSpeed))

        let trackRect = CGRect(x: trackX, y: trackY, width: trackWidth, height: trackHeight)
        let fillRect = CGRect(x: trackX, y: trackY, width: trackWidth * clampedSpeed, height: trackHeight)

        context.fill(Path(roundedRect: trackRect, cornerRadius: 4), with: .color(.black.opacity(0.55)))
        context.stroke(Path(roundedRect: trackRect, cornerRadius: 4), with: .color(.white.opacity(0.45)), lineWidth: 1)
        context.fill(Path(roundedRect: fillRect, cornerRadius: 4), with: .color(.white.opacity(0.95)))

        let speed = Text(String(format: "%.1fx", state.speedMultiplier))
            .font(.system(size: 12, weight: .black, design: .rounded))
            .foregroundStyle(.white)
        context.draw(speed, at: CGPoint(x: trackRect.midX, y: trackY - 10), anchor: .center)
    }

    private func drawOverlay(in context: GraphicsContext, size: CGSize) {
        let overlayRect = CGRect(x: 16, y: size.height * 0.34, width: size.width - 32, height: 58)
        context.fill(Path(roundedRect: overlayRect, cornerRadius: 8), with: .color(.black.opacity(0.35)))

        let title = state.phase == .gameOver ? "Game Over" : "Tap to Start"
        context.draw(
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white),
            at: CGPoint(x: size.width / 2, y: overlayRect.midY - 10),
            anchor: .center
        )

        let subtitle = state.phase == .gameOver ? "Tap to Restart" : "Crown changes speed"
        context.draw(
            Text(subtitle)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.82)),
            at: CGPoint(x: size.width / 2, y: overlayRect.midY + 13),
            anchor: .center
        )
    }
}
