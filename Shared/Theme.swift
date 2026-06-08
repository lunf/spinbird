import SwiftUI

enum Theme: String, CaseIterable, Codable, Identifiable {
    case day
    case night
    case space

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .day: return "Day"
        case .night: return "Night"
        case .space: return "Space"
        }
    }

    var backgroundTop: Color {
        switch self {
        case .day: return Color(red: 0.45, green: 0.76, blue: 0.98)
        case .night: return Color(red: 0.06, green: 0.09, blue: 0.19)
        case .space: return Color(red: 0.03, green: 0.02, blue: 0.10)
        }
    }

    var backgroundBottom: Color {
        switch self {
        case .day: return Color(red: 0.82, green: 0.95, blue: 1.0)
        case .night: return Color(red: 0.11, green: 0.16, blue: 0.31)
        case .space: return Color(red: 0.12, green: 0.04, blue: 0.24)
        }
    }

    var pipeColor: Color {
        switch self {
        case .day: return Color(red: 0.95, green: 0.34, blue: 0.20)
        case .night: return Color(red: 0.96, green: 0.74, blue: 0.26)
        case .space: return Color(red: 0.75, green: 0.42, blue: 1.0)
        }
    }

    var pipeHighlightColor: Color {
        switch self {
        case .day: return Color(red: 1.0, green: 0.62, blue: 0.38)
        case .night: return Color(red: 1.0, green: 0.90, blue: 0.45)
        case .space: return Color(red: 0.93, green: 0.72, blue: 1.0)
        }
    }

    var pipeShadowColor: Color {
        switch self {
        case .day: return Color(red: 0.50, green: 0.12, blue: 0.08)
        case .night: return Color(red: 0.48, green: 0.28, blue: 0.04)
        case .space: return Color(red: 0.32, green: 0.12, blue: 0.58)
        }
    }
}
