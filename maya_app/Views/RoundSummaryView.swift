import SwiftUI

struct RoundSummaryView: View {
    @EnvironmentObject var session: GameSession
    @State private var appeared = false
    private let allCards = KingdomsQuestions.all

    var correctCount: Int { session.roundCorrectCount }
    var totalCount: Int { session.roundResults.count }
    var coinsChange: Int { session.roundCoinsChange }
    var newMastered: Int { session.roundResults.filter { $0.betLevel == .high && $0.wasCorrect }.count }

    var grade: String {
        let pct = Double(correctCount) / Double(max(totalCount, 1))
        switch pct {
        case 0.9...: return "🏆 Amazing!"
        case 0.7...: return "🌟 Great job!"
        case 0.5...: return "👍 Good effort!"
        default:     return "💪 Keep going!"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.55, green: 0.20, blue: 0.85),
                                    Color(red: 0.30, green: 0.10, blue: 0.55)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("ROUND COMPLETE!")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 60)

                Text(grade)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 8)

                AnimalCharacterView(animal: session.roundAnimal, size: 100, mood: .happy)
                    .padding(.top, 20)

                // Score cards
                HStack(spacing: 14) {
                    SummaryCard(icon: "🎯", value: "\(correctCount)/\(totalCount)", label: "Correct")
                    SummaryCard(icon: coinsChange >= 0 ? "📈" : "📉",
                                value: (coinsChange >= 0 ? "+" : "") + "\(coinsChange)",
                                label: "Points")
                    if newMastered > 0 {
                        SummaryCard(icon: "⭐️", value: "+\(newMastered)", label: "Mastered")
                    }
                }
                .padding(.top, 28)
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 30)
                .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.1), value: appeared)

                // Total balance
                VStack(spacing: 4) {
                    Text("Total Points")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                    Text("\(session.profile.coinBalance) pts")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.top, 24)
                .opacity(appeared ? 1 : 0)
                .animation(.easeIn.delay(0.3), value: appeared)

                // Round breakdown
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(Array(session.roundResults.enumerated()), id: \.offset) { _, result in
                            RoundResultRow(result: result)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .frame(maxHeight: 200)
                .opacity(appeared ? 1 : 0)
                .animation(.easeIn.delay(0.4), value: appeared)

                Spacer()

                // Buttons
                VStack(spacing: 12) {
                    Button {
                        session.startRound(from: allCards)
                    } label: {
                        Text("PLAY AGAIN")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color(red: 0.10, green: 0.80, blue: 0.45))
                                    .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)
                            )
                    }

                    HStack(spacing: 12) {
                        Button {
                            session.openShop()
                        } label: {
                            Text("🛒 SHOP")
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(Color(red: 0.95, green: 0.65, blue: 0.10))
                                )
                        }

                        Button {
                            session.returnHome()
                        } label: {
                            Text("HOME")
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(RoundedRectangle(cornerRadius: 18).fill(.white.opacity(0.15)))
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 50)
                .opacity(appeared ? 1 : 0)
                .animation(.easeIn.delay(0.5), value: appeared)
            }
        }
        .onAppear {
            appeared = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { appeared = true }
        }
    }
}

struct SummaryCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(icon).font(.system(size: 24))
            Text(value)
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.15)))
    }
}

struct RoundResultRow: View {
    let result: RoundResult

    var body: some View {
        HStack(spacing: 10) {
            Text(result.wasCorrect ? "✅" : "❌")
            Text(result.card.question)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
            Spacer()
            Text((result.coinsChange >= 0 ? "+" : "") + "\(result.coinsChange)")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(result.wasCorrect ? Color(red: 0.4, green: 1.0, blue: 0.6) : Color(red: 1.0, green: 0.5, blue: 0.5))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.10)))
    }
}
