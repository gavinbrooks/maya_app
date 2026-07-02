import SwiftUI
import Combine

struct HomeView: View {
    @EnvironmentObject var session: GameSession
    @State private var animal: AnimalType = .capybara
    @State private var bounce = false
    @State private var showGallery = false
    private let allCards = KingdomsQuestions.all

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(red: 0.20, green: 0.60, blue: 0.95),
                                    Color(red: 0.10, green: 0.35, blue: 0.75)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            // DEBUG: gallery button — top-left
            Button { showGallery = true } label: {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white.opacity(0.50))
                    .padding(12)
                    .background(Circle().fill(.white.opacity(0.15)))
            }
            .padding(.leading, 20)
            .padding(.top, 56)
            .zIndex(1)

            VStack(spacing: 0) {
                VStack(spacing: 4) {
                    Text("MAYA'S")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .kerning(6)
                    Text("KINGDOM\nQUIZ")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 50)

                Spacer()

                // Character + name animate together via .id
                VStack(spacing: 12) {
                    AnimalCharacterView(animal: animal, size: 130, mood: .happy)
                        .id(animal)
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.55).combined(with: .opacity),
                            removal:   .scale(scale: 1.40).combined(with: .opacity)
                        ))

                    Text(animal.name)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .id(animal)
                        .transition(.opacity)
                }
                .offset(y: bounce ? -10 : 0)
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: bounce)
                .onAppear { bounce = true }
                .onReceive(Timer.publish(every: 2.5, on: .main, in: .common).autoconnect()) { _ in
                    let unlocked = Array(session.profile.unlockedAnimals)
                    let others = unlocked.filter { $0 != animal }
                    guard let next = others.randomElement() else { return }
                    withAnimation(.easeInOut(duration: 0.35)) { animal = next }
                }

                Spacer()

                // Points balance
                HStack(spacing: 6) {
                    Text("\(session.profile.coinBalance)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("pts")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.80))
                        .padding(.bottom, 4)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.20)))

                // Stats row
                HStack(spacing: 20) {
                    StatBadge(label: "Mastered", value: "\(session.profile.masteredCount)", icon: "⭐️")
                    StatBadge(label: "Total Cards", value: "\(allCards.count)", icon: "📚")
                }
                .padding(.top, 16)

                Spacer()

                // Start button
                Button { session.startRound(from: allCards) } label: {
                    Text("START ROUND")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(red: 0.10, green: 0.80, blue: 0.45))
                                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 6)
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showGallery) { AnimalGalleryView() }
        .onAppear {
            let unlocked = Array(session.profile.unlockedAnimals)
            animal = unlocked.randomElement() ?? .capybara
        }
    }
}

struct StatBadge: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Text(icon).font(.system(size: 20))
            Text(value)
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.15)))
    }
}
