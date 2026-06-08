import Foundation

struct Bird: Equatable {
    var x: Double
    var y: Double
    var velocityY: Double
    var radius: Double = GameConstants.birdRadius

    var frame: CGRect {
        CGRect(
            x: x - radius,
            y: y - radius,
            width: radius * 2,
            height: radius * 2
        )
    }
}
