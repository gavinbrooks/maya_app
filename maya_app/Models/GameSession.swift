import Foundation
import SwiftUI
import Combine

enum GamePhase {
    case home, ready, betting, question, result, roundSummary, shop
}

struct RoundResult {
    let card: FlashCard
    let betLevel: BetLevel
    let wasCorrect: Bool
    let coinsChange: Int
}

enum AnimalRarity {
    case common, uncommon, rare

    static func of(_ animal: AnimalType) -> AnimalRarity {
        switch animal {
        case .capybara, .panda, .axolotl, .hamster:       return .common
        case .otter, .koala, .sloth, .sealPup:            return .uncommon
        case .redPanda, .tigerCub, .hedgehog, .fawn:      return .rare
        }
    }

    var label: String {
        switch self {
        case .common:   return "COMMON"
        case .uncommon: return "UNCOMMON"
        case .rare:     return "RARE"
        }
    }

    var stars: String {
        switch self {
        case .common:   return "★"
        case .uncommon: return "★★"
        case .rare:     return "★★★"
        }
    }

    var borderColor: Color {
        switch self {
        case .common:   return Color(red: 0.62, green: 0.65, blue: 0.72)
        case .uncommon: return Color(red: 0.35, green: 0.65, blue: 0.98)
        case .rare:     return Color(red: 0.98, green: 0.78, blue: 0.12)
        }
    }

    var glowColor: Color {
        switch self {
        case .common:   return .clear
        case .uncommon: return Color(red: 0.35, green: 0.65, blue: 0.98).opacity(0.40)
        case .rare:     return Color(red: 0.98, green: 0.78, blue: 0.12).opacity(0.55)
        }
    }
}

struct PackResult {
    let animal: AnimalType
    let isNew: Bool
    var rarity: AnimalRarity { AnimalRarity.of(animal) }
}

@MainActor
class GameSession: ObservableObject {
    @Published var phase: GamePhase = .home
    @Published var roundAnimal: AnimalType = .capybara
    @Published var currentCards: [FlashCard] = []
    @Published var currentIndex: Int = 0
    @Published var selectedBet: BetLevel? = nil
    @Published var selectedAnswerIndex: Int? = nil
    @Published var roundResults: [RoundResult] = []
    @Published var profile: PlayerProfile
    @Published var showMasteredCelebration: Bool = false

    private let persistence = PersistenceService.shared

    init() {
        self.profile = persistence.loadProfile()
        self.roundAnimal = profile.unlockedAnimals.randomElement() ?? .capybara
    }

    var currentCard: FlashCard? {
        guard currentIndex < currentCards.count else { return nil }
        return currentCards[currentIndex]
    }

    var isLastCard: Bool { currentIndex >= currentCards.count - 1 }
    var roundCoinsChange: Int { roundResults.reduce(0) { $0 + $1.coinsChange } }
    var roundCorrectCount: Int { roundResults.filter(\.wasCorrect).count }

    // MARK: - Round flow

    func startRound(from allCards: [FlashCard]) {
        let due = SpacedRepetitionService.dueCards(from: allCards, profile: profile)
        let selected = Array(due.shuffled().prefix(10))
        currentCards = selected.isEmpty ? Array(allCards.shuffled().prefix(10)) : selected
        currentIndex = 0
        selectedBet = nil
        selectedAnswerIndex = nil
        roundResults = []
        roundAnimal = profile.unlockedAnimals.randomElement() ?? .capybara
        phase = .ready
    }

    func confirmReady() { phase = .betting }

    func placeBet(_ bet: BetLevel) {
        selectedBet = bet
        phase = .question
    }

    func submitAnswer(_ answerIndex: Int) {
        guard let card = currentCard, let bet = selectedBet else { return }
        selectedAnswerIndex = answerIndex
        let correct = answerIndex == card.correctAnswerIndex
        let coinsChange = correct ? bet.coins : -bet.coins

        profile.totalAnswered += 1
        if correct { profile.totalCorrect += 1 }

        let safeCoinChange = max(coinsChange, -profile.coinBalance)
        profile.coinBalance = max(0, profile.coinBalance + safeCoinChange)

        var progress = profile.progress(for: card)
        progress.totalAttempts += 1
        if correct {
            progress.totalCorrect += 1
            progress.intervalDays = bet.correctInterval
            if bet == .high {
                progress.isMastered = true
                showMasteredCelebration = true
            }
        } else {
            progress.isMastered = false
            progress.intervalDays = bet.wrongInterval
        }
        progress.nextReviewDate = Date().addingTimeInterval(progress.intervalDays * 86400)
        profile.updateProgress(for: card, progress: progress)

        roundResults.append(RoundResult(card: card, betLevel: bet, wasCorrect: correct, coinsChange: safeCoinChange))
        persistence.saveProfile(profile)
        phase = .result
    }

    func nextCard() {
        showMasteredCelebration = false
        if isLastCard {
            phase = .roundSummary
        } else {
            currentIndex += 1
            selectedBet = nil
            selectedAnswerIndex = nil
            phase = .betting
        }
    }

    func returnHome() { phase = .home }
    func openShop()   { phase = .shop }
    func leaveShop()  { phase = .home }

    // MARK: - Lucky pack shop

    static let packCost = 1000
    static let minBalance = 500  // balance can never fall below this after a purchase

    var canBuyPack: Bool { profile.coinBalance - GameSession.packCost >= GameSession.minBalance }

    func buyPack() -> [PackResult] {
        guard canBuyPack else { return [] }
        profile.coinBalance -= GameSession.packCost

        let count = Int.random(in: 1...3)
        var results: [PackResult] = []
        for _ in 0..<count {
            let animal = weightedRandomAnimal()
            let isNew = !profile.isUnlocked(animal)
            profile.unlock(animal)
            results.append(PackResult(animal: animal, isNew: isNew))
        }

        persistence.saveProfile(profile)
        return results
    }

    private func weightedRandomAnimal() -> AnimalType {
        // Common ×20, Uncommon ×10, Rare ×5  (total 120)
        let weights: [(AnimalType, Int)] = [
            (.capybara, 20), (.panda, 20), (.axolotl, 20), (.hamster, 20),
            (.otter,    10), (.koala, 10), (.sloth,   10), (.sealPup, 10),
            (.redPanda,  5), (.tigerCub, 5), (.hedgehog, 5), (.fawn,   5),
        ]
        let total = weights.reduce(0) { $0 + $1.1 }
        var roll = Int.random(in: 0..<total)
        for (animal, weight) in weights {
            if roll < weight { return animal }
            roll -= weight
        }
        return .capybara
    }
}
