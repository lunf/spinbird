import SwiftUI

enum BirdSkin: String, CaseIterable, Codable, Identifiable {
    case yellow
    case blue
    case red

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .yellow: return "Yellow"
        case .blue: return "Blue"
        case .red: return "Red"
        }
    }

    var color: Color {
        switch self {
        case .yellow: return .yellow
        case .blue: return .cyan
        case .red: return .red
        }
    }
}
