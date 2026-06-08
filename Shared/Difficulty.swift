enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case easy
    case normal
    case hard

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .normal: return "Normal"
        case .hard: return "Hard"
        }
    }

    var gravity: Double {
        switch self {
        case .easy: return 540
        case .normal: return 660
        case .hard: return 780
        }
    }

    var flapImpulse: Double {
        switch self {
        case .easy: return -230
        case .normal: return -255
        case .hard: return -275
        }
    }

    var pipeSpeed: Double {
        switch self {
        case .easy: return 88
        case .normal: return 112
        case .hard: return 138
        }
    }

    var pipeGap: Double {
        switch self {
        case .easy: return 84
        case .normal: return 72
        case .hard: return 62
        }
    }
}
