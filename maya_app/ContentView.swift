import SwiftUI

struct ContentView: View {
    @EnvironmentObject var session: GameSession

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                switch session.phase {
                case .home:
                    HomeView()
                case .ready:
                    ReadyView()
                        .transition(.asymmetric(insertion: .move(edge: .bottom), removal: .opacity))
                case .betting:
                    BettingView()
                        .transition(.asymmetric(insertion: .move(edge: .trailing),
                                                removal: .move(edge: .leading)))
                case .question:
                    QuestionView()
                        .transition(.asymmetric(insertion: .move(edge: .trailing),
                                                removal: .move(edge: .leading)))
                case .result:
                    ResultView()
                        .transition(.scale(scale: 0.92).combined(with: .opacity))
                case .roundSummary:
                    RoundSummaryView()
                        .transition(.asymmetric(insertion: .move(edge: .bottom),
                                                removal: .move(edge: .bottom)))
                case .shop:
                    ShopView()
                        .transition(.asymmetric(insertion: .move(edge: .trailing),
                                                removal: .move(edge: .trailing)))
                }
            }
            .animation(.easeInOut(duration: 0.35), value: session.phase)

            // Universal back button — bottom-right, hidden on home screen
            if session.phase != .home {
                Button(action: session.returnHome) {
                    HStack(spacing: 5) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("HOME")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(.white.opacity(0.90))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(.black.opacity(0.30)))
                }
                .padding(.trailing, 20)
                .padding(.bottom, 44)
                .transition(.opacity)
                .zIndex(1)
            }
        }
    }
}
