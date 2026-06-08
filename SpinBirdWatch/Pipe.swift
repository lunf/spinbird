import Foundation

struct Pipe: Identifiable, Equatable {
    let id: UUID
    var x: Double
    var gapCenterY: Double
    var gapHeight: Double
    var width: Double
    var hasScored: Bool

    init(
        id: UUID = UUID(),
        x: Double,
        gapCenterY: Double,
        gapHeight: Double,
        width: Double = GameConstants.pipeWidth,
        hasScored: Bool = false
    ) {
        self.id = id
        self.x = x
        self.gapCenterY = gapCenterY
        self.gapHeight = gapHeight
        self.width = width
        self.hasScored = hasScored
    }

    var gapTop: Double { gapCenterY - gapHeight / 2 }
    var gapBottom: Double { gapCenterY + gapHeight / 2 }

    func topRect(in size: CGSize) -> CGRect {
        let top = GameConstants.pipeTopInset
        return CGRect(
            x: x,
            y: top,
            width: width,
            height: max(0, gapTop - top)
        )
    }

    func bottomRect(in size: CGSize) -> CGRect {
        let bottom = max(GameConstants.pipeTopInset, size.height - GameConstants.pipeBottomInset)
        return CGRect(
            x: x,
            y: min(bottom, gapBottom),
            width: width,
            height: max(0, bottom - gapBottom)
        )
    }
}
