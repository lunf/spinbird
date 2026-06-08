import SwiftUI

struct GameView: View {
    @StateObject private var inputController = WatchInputController()

    @State private var engine = GameEngine()
    @State private var lastFrameDate: Date?
    private let frameTimer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                GameRenderer(state: engine.state, config: engine.config)
                    .draw(in: context, size: size)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                handleTap(size: proxy.size)
            }
            .onReceive(frameTimer) { date in
                updateGame(date: date, size: proxy.size)
            }
        }
        .ignoresSafeArea()
        .focusable(true)
        .digitalCrownRotation(
            $inputController.crownValue,
            from: -100,
            through: 100,
            by: 0.05,
            sensitivity: .medium,
            isContinuous: true,
            isHapticFeedbackEnabled: engine.config.hapticsEnabled
        )
    }

    private func handleTap(size: CGSize) {
        if engine.state.phase == .gameOver {
            engine.reset(size: size)
        }

        engine.startIfNeeded(size: size)
        engine.flap()
    }

    private func updateGame(date: Date, size: CGSize) {
        defer { lastFrameDate = date }

        let crownDelta = inputController.consumeCrownDelta()
        if crownDelta != 0 {
            engine.adjustSpeed(by: crownDelta)
        }

        guard let lastFrameDate else {
            engine.reset(size: size)
            return
        }

        let events = engine.update(deltaTime: date.timeIntervalSince(lastFrameDate), size: size)
        let haptics = HapticsManager(isEnabled: engine.config.hapticsEnabled)
        for event in events {
            haptics.play(for: event)
        }
    }
}

#Preview {
    GameView()
}
