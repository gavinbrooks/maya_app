import Foundation

struct CardProgress: Codable {
    var cardId: UUID
    var intervalDays: Double
    var nextReviewDate: Date
    var isMastered: Bool
    var totalCorrect: Int
    var totalAttempts: Int

    init(cardId: UUID) {
        self.cardId = cardId
        self.intervalDays = 0
        self.nextReviewDate = Date()
        self.isMastered = false
        self.totalCorrect = 0
        self.totalAttempts = 0
    }

    var isDue: Bool {
        Date() >= nextReviewDate
    }
}
