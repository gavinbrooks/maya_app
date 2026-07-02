import Foundation

struct FlashCard: Identifiable, Codable, Equatable {
    let id: UUID
    let question: String
    let answers: [String]
    let correctAnswerIndex: Int
    let topic: String

    static func == (lhs: FlashCard, rhs: FlashCard) -> Bool {
        lhs.id == rhs.id
    }
}

enum BetLevel: String, Codable, CaseIterable {
    case low = "Low"
    case mid = "Medium"
    case high = "High"

    var coins: Int {
        switch self {
        case .low: return 75
        case .mid: return 200
        case .high: return 500
        }
    }

    var label: String { rawValue }

    var emoji: String {
        switch self {
        case .low: return "🤔"
        case .mid: return "😊"
        case .high: return "🔥"
        }
    }

    var color: String {
        switch self {
        case .low: return "betLow"
        case .mid: return "betMid"
        case .high: return "betHigh"
        }
    }

    /// Next review interval in days when answered correctly at this bet level
    var correctInterval: Double {
        switch self {
        case .low: return 2
        case .mid: return 5
        case .high: return 21
        }
    }

    /// Next review interval in days when answered incorrectly at this bet level
    var wrongInterval: Double {
        switch self {
        case .low: return 0.5
        case .mid: return 1
        case .high: return 1
        }
    }
}
