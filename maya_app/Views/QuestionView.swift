import SwiftUI

struct QuestionView: View {
    @EnvironmentObject var session: GameSession
    @State private var displayOrder: [(origIdx: Int, text: String)] = []

    var card: FlashCard? { session.currentCard }
    var bet: BetLevel? { session.selectedBet }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.15, green: 0.15, blue: 0.30),
                                    Color(red: 0.08, green: 0.08, blue: 0.20)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    if let bet = bet {
                        HStack(spacing: 6) {
                            Text(bet.emoji)
                            Text("Betting \(bet.coins) pts")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(.white.opacity(0.15)))
                    }
                    Spacer()
                    Text("\(session.profile.coinBalance) pts")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)

                AnimalCharacterView(animal: session.roundAnimal, size: 90, mood: .neutral)
                    .drawingGroup()
                    .padding(.top, 20)

                if let card = card {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            Text(card.question)
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                                .background(RoundedRectangle(cornerRadius: 24).fill(.white.opacity(0.12)))
                                .padding(.horizontal, 20)
                                .padding(.top, 20)

                            VStack(spacing: 12) {
                                ForEach(Array(displayOrder.enumerated()), id: \.offset) { pos, item in
                                    AnswerButton(index: pos, text: item.text) {
                                        withAnimation(.spring(response: 0.3)) {
                                            session.submitAnswer(item.origIdx)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
        }
        .onAppear { prepareAnswers() }
        .onChange(of: session.currentCard?.id) { _, _ in prepareAnswers() }
    }

    private func prepareAnswers() {
        guard let card = session.currentCard else { return }
        displayOrder = card.answers.enumerated()
            .map { (origIdx: $0.offset, text: $0.element) }
            .shuffled()
    }
}

struct AnswerButton: View {
    let index: Int
    let text: String
    let action: () -> Void

    let labels = ["A", "B", "C", "D"]
    let colors: [Color] = [
        Color(red: 0.90, green: 0.30, blue: 0.35),
        Color(red: 0.20, green: 0.60, blue: 0.90),
        Color(red: 0.90, green: 0.70, blue: 0.10),
        Color(red: 0.20, green: 0.75, blue: 0.45),
    ]

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(labels[index % 4])
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(.white.opacity(0.25)))
                Text(text)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colors[index % colors.count])
                    .shadow(color: colors[index % colors.count].opacity(0.4), radius: 6, x: 0, y: 4)
            )
        }
    }
}
