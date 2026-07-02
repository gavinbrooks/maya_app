import SwiftUI

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to:    CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

struct BettingView: View {
    @EnvironmentObject var session: GameSession

    var card: FlashCard? { session.currentCard }
    var cardNumber: Int { session.currentIndex + 1 }
    var totalCards: Int { session.currentCards.count }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.95, green: 0.88, blue: 0.20),
                                    Color(red: 0.90, green: 0.60, blue: 0.05)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress + points
                HStack {
                    Text("Question \(cardNumber)/\(totalCards)")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                    Spacer()
                    Text("\(session.profile.coinBalance) pts")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)

                // Character + speech bubble side by side
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("How sure are you?")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(Color(red: 0.15, green: 0.10, blue: 0.05))
                        Text("Choose your bet!")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.black.opacity(0.55))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.white)
                            .shadow(color: .black.opacity(0.15), radius: 6, x: 2, y: 4)
                    )
                    .overlay(alignment: .trailing) {
                        Triangle()
                            .fill(.white)
                            .frame(width: 14, height: 14)
                            .rotationEffect(.degrees(90))
                            .offset(x: 10)
                    }

                    AnimalCharacterView(animal: session.roundAnimal, size: 100, mood: .thinking)
                }
                .padding(.horizontal, 28)
                .padding(.top, 16)

                // Question card
                if let card = card {
                    VStack(spacing: 10) {
                        Text(card.topic.uppercased())
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(.black.opacity(0.25)))

                        Text(card.question)
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(Color(red: 0.15, green: 0.10, blue: 0.05))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white.opacity(0.85))
                                    .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 4)
                            )
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 16)
                }

                Spacer()

                // Bet buttons
                VStack(spacing: 14) {
                    BetButton(level: .high, currentBalance: session.profile.coinBalance) {
                        session.placeBet(.high)
                    }
                    BetButton(level: .mid, currentBalance: session.profile.coinBalance) {
                        session.placeBet(.mid)
                    }
                    BetButton(level: .low, currentBalance: session.profile.coinBalance) {
                        session.placeBet(.low)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
        }
    }
}

struct BetButton: View {
    let level: BetLevel
    let currentBalance: Int
    let action: () -> Void

    var canAfford: Bool { currentBalance >= level.coins }

    var bgColor: Color {
        switch level {
        case .high: return Color(red: 0.95, green: 0.30, blue: 0.30)
        case .mid:  return Color(red: 0.20, green: 0.65, blue: 0.95)
        case .low:  return Color(red: 0.35, green: 0.80, blue: 0.45)
        }
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Text(level.emoji)
                    .font(.system(size: 30))
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.label.uppercased())
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("I'm \(level == .high ? "very" : level == .mid ? "pretty" : "not very") sure")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Text("\(level.coins) pts")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(canAfford ? bgColor : Color.gray.opacity(0.5))
                    .shadow(color: canAfford ? bgColor.opacity(0.5) : .clear, radius: 8, x: 0, y: 5)
            )
        }
        .disabled(!canAfford)
    }
}
