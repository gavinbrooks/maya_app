import Foundation

enum SpacedRepetitionService {
    static func dueCards(from cards: [FlashCard], profile: PlayerProfile) -> [FlashCard] {
        cards.filter { card in
            let key = card.id.uuidString
            guard let progress = profile.cardProgress[key] else { return true }
            return progress.isDue
        }
    }
}
