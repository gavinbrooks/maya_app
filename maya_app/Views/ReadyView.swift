import SwiftUI

struct ReadyView: View {
    @EnvironmentObject var session: GameSession
    @State private var scale: CGFloat = 0.5
    @State private var appeared = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.10, green: 0.55, blue: 0.90),
                                    Color(red: 0.05, green: 0.25, blue: 0.65)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 100)

                AnimalCharacterView(animal: session.roundAnimal, size: 160, mood: .happy)
                    .drawingGroup()
                    .scaleEffect(scale)
                    .animation(.spring(response: 0.5, dampingFraction: 0.55), value: scale)

                Text(session.roundAnimal.name)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 20)

                Text("is asking the questions!")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.80))
                    .padding(.top, 4)

                Spacer()

                Text("Are you ready?")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeIn.delay(0.4), value: appeared)

                Button { session.confirmReady() } label: {
                    Text("LET'S GO! 🚀")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(Color(red: 0.05, green: 0.25, blue: 0.65))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 6)
                        )
                }
                .padding(.horizontal, 32)
                .padding(.top, 20)
                .padding(.bottom, 55)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.5), value: appeared)
            }
        }
        .onAppear {
            scale = 0.5
            appeared = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                scale = 1.0
                appeared = true
            }
        }
    }
}
