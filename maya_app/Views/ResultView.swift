import SwiftUI

struct ResultView: View {
    @EnvironmentObject var session: GameSession
    @State private var scale: CGFloat = 0.4
    @State private var showDetails = false

    var lastResult: RoundResult? { session.roundResults.last }
    var isCorrect: Bool { lastResult?.wasCorrect ?? false }
    var coinsChange: Int { lastResult?.coinsChange ?? 0 }
    var isMastered: Bool { session.showMasteredCelebration }

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Result badge
                VStack(spacing: 12) {
                    Text(isCorrect ? "✅" : "❌")
                        .font(.system(size: 80))
                        .scaleEffect(scale)
                        .animation(.spring(response: 0.4, dampingFraction: 0.55), value: scale)

                    Text(isCorrect ? "CORRECT!" : "WRONG!")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    if isMastered {
                        Text("⭐️ MASTERED! ⭐️")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(.yellow)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.20)))
                    }
                }

                // Character reaction
                AnimalCharacterView(animal: session.roundAnimal, size: 110,
                                    mood: isCorrect ? .happy : .sad)
                    .padding(.top, 24)

                // Points change
                Text(coinsChange >= 0 ? "+\(coinsChange) pts" : "\(coinsChange) pts")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(coinsChange >= 0 ? Color(red: 0.2, green: 0.95, blue: 0.5) : Color(red: 1.0, green: 0.5, blue: 0.5))
                    .opacity(showDetails ? 1 : 0)
                    .scaleEffect(showDetails ? 1 : 0.5)
                    .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(0.3), value: showDetails)
                    .padding(.top, 28)

                // Correct answer reveal
                if !isCorrect, let card = session.currentCard, lastResult != nil {
                    VStack(spacing: 6) {
                        Text("Correct answer:")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.75))
                        Text(card.answers[card.correctAnswerIndex])
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.15)))
                    .padding(.horizontal, 32)
                    .padding(.top, 20)
                    .opacity(showDetails ? 1 : 0)
                    .animation(.easeIn.delay(0.5), value: showDetails)
                }

                Spacer()

                // Next button
                Button { session.nextCard() } label: {
                    Text(session.isLastCard ? "SEE RESULTS" : "NEXT QUESTION")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(.white.opacity(0.25))
                                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 4)
                        )
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 50)
                .opacity(showDetails ? 1 : 0)
                .animation(.easeIn.delay(0.6), value: showDetails)
            }
        }
        .onAppear {
            scale = 0.4
            showDetails = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                scale = 1.0
                showDetails = true
            }
        }
    }

    var backgroundColor: LinearGradient {
        if isCorrect {
            return LinearGradient(colors: [Color(red: 0.10, green: 0.55, blue: 0.30),
                                           Color(red: 0.05, green: 0.35, blue: 0.20)],
                                  startPoint: .top, endPoint: .bottom)
        } else {
            return LinearGradient(colors: [Color(red: 0.65, green: 0.10, blue: 0.15),
                                           Color(red: 0.40, green: 0.05, blue: 0.08)],
                                  startPoint: .top, endPoint: .bottom)
        }
    }
}
