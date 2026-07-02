import Foundation

struct PlayerProfile: Codable {
    var coinBalance: Int
    var totalCorrect: Int
    var totalAnswered: Int
    var cardProgress: [String: CardProgress]
    var unlockedAnimals: Set<AnimalType>

    static let startingBalance = 1000
    static let startingAnimals: Set<AnimalType> = [.capybara, .panda]

    init() {
        coinBalance = PlayerProfile.startingBalance
        totalCorrect = 0
        totalAnswered = 0
        cardProgress = [:]
        unlockedAnimals = PlayerProfile.startingAnimals
    }

    // Custom decoder for backward compatibility with saves missing unlockedAnimals
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        coinBalance     = try c.decodeIfPresent(Int.self,                     forKey: .coinBalance)     ?? PlayerProfile.startingBalance
        totalCorrect    = try c.decodeIfPresent(Int.self,                     forKey: .totalCorrect)    ?? 0
        totalAnswered   = try c.decodeIfPresent(Int.self,                     forKey: .totalAnswered)   ?? 0
        cardProgress    = try c.decodeIfPresent([String: CardProgress].self,  forKey: .cardProgress)    ?? [:]
        unlockedAnimals = try c.decodeIfPresent(Set<AnimalType>.self,         forKey: .unlockedAnimals) ?? PlayerProfile.startingAnimals
    }

    var masteredCount: Int {
        cardProgress.values.filter(\.isMastered).count
    }

    mutating func progress(for card: FlashCard) -> CardProgress {
        let key = card.id.uuidString
        if cardProgress[key] == nil {
            cardProgress[key] = CardProgress(cardId: card.id)
        }
        return cardProgress[key]!
    }

    mutating func updateProgress(for card: FlashCard, progress: CardProgress) {
        cardProgress[card.id.uuidString] = progress
    }

    mutating func unlock(_ animal: AnimalType) {
        unlockedAnimals.insert(animal)
    }

    func isUnlocked(_ animal: AnimalType) -> Bool {
        unlockedAnimals.contains(animal)
    }
}
