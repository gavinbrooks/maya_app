import SwiftUI

struct ShopView: View {
    @EnvironmentObject var session: GameSession

    @State private var shakeOffset: CGFloat = 0
    @State private var packScale: CGFloat = 1.0
    @State private var packOpacity: Double = 1.0
    @State private var burstOpacity: Double = 0.0
    @State private var packResults: [PackResult]? = nil
    @State private var revealedCount: Int = 0
    @State private var showButtons: Bool = false
    @State private var isOpening: Bool = false

    var canAfford: Bool { session.canBuyPack }

    var ptsNeeded: Int {
        max(0, GameSession.packCost + GameSession.minBalance - session.profile.coinBalance)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.08, blue: 0.30),
                         Color(red: 0.06, green: 0.04, blue: 0.18)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            if let results = packResults {
                revealView(results: results)
                    .transition(.opacity)
            } else {
                idleView
                    .transition(.opacity)
            }

            // Burst flash overlay
            Color.white
                .opacity(burstOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .animation(.easeInOut(duration: 0.25), value: packResults == nil)
    }

    // MARK: - Idle View

    var idleView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                Text("LUCKY BAG")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("\(session.profile.coinBalance) pts available")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(.top, 64)
            .padding(.bottom, 44)

            PackCardView()
                .scaleEffect(packScale)
                .opacity(packOpacity)
                .offset(x: shakeOffset)

            Spacer()

            VStack(spacing: 14) {
                Button(action: openPack) {
                    HStack(spacing: 8) {
                        Text("🎁")
                        Text("OPEN  —  1,000 pts")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                    }
                    .foregroundStyle(canAfford ? .white : .white.opacity(0.35))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(canAfford
                                  ? LinearGradient(colors: [Color(red: 0.95, green: 0.65, blue: 0.05),
                                                            Color(red: 0.85, green: 0.45, blue: 0.02)],
                                                   startPoint: .top, endPoint: .bottom)
                                  : LinearGradient(colors: [.white.opacity(0.12), .white.opacity(0.08)],
                                                   startPoint: .top, endPoint: .bottom))
                            .shadow(color: canAfford
                                    ? Color(red: 1, green: 0.7, blue: 0.1).opacity(0.45)
                                    : .clear,
                                    radius: 14, x: 0, y: 7)
                    )
                }
                .disabled(!canAfford || isOpening)

                if !canAfford {
                    Text("Earn \(ptsNeeded) more pts to open a pack")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)
                }

                Button(action: session.leaveShop) {
                    Text("Go Back")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 52)
        }
    }

    // MARK: - Reveal View

    func revealView(results: [PackResult]) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("YOU GOT!")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .white.opacity(0.3), radius: 10)
                Text("\(session.profile.coinBalance) pts remaining")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(.top, 70)
            .padding(.bottom, 40)

            Spacer()

            HStack(alignment: .top, spacing: 14) {
                ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                    if index < revealedCount {
                        AnimalPackCard(result: result)
                            .transition(
                                .scale(scale: 0.15, anchor: .bottom)
                                .combined(with: .opacity)
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)

            Spacer()

            if showButtons {
                VStack(spacing: 14) {
                    if canAfford {
                        Button(action: resetAndOpen) {
                            HStack(spacing: 8) {
                                Text("🎁")
                                Text("OPEN ANOTHER  —  1,000 pts")
                                    .font(.system(size: 17, weight: .black, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.95, green: 0.65, blue: 0.05),
                                                 Color(red: 0.85, green: 0.45, blue: 0.02)],
                                        startPoint: .top, endPoint: .bottom))
                                    .shadow(color: Color(red: 1, green: 0.7, blue: 0.1).opacity(0.4),
                                            radius: 10, x: 0, y: 5)
                            )
                        }
                    }

                    Button(action: session.leaveShop) {
                        Text("CONTINUE")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color(red: 0.10, green: 0.80, blue: 0.45))
                                    .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)
                            )
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 52)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    // MARK: - Actions

    func openPack() {
        guard canAfford, !isOpening else { return }
        isOpening = true
        let results = session.buyPack()

        Task { @MainActor in
            // Shake left-right
            for _ in 0..<5 {
                withAnimation(.easeInOut(duration: 0.065)) { shakeOffset = 13 }
                try? await Task.sleep(for: .milliseconds(65))
                withAnimation(.easeInOut(duration: 0.065)) { shakeOffset = -13 }
                try? await Task.sleep(for: .milliseconds(65))
            }
            withAnimation(.easeOut(duration: 0.05)) { shakeOffset = 0 }
            try? await Task.sleep(for: .milliseconds(60))

            // Scale up + flash burst
            withAnimation(.easeIn(duration: 0.20)) {
                packScale = 1.7
                packOpacity = 0
                burstOpacity = 1.0
            }
            try? await Task.sleep(for: .milliseconds(200))
            withAnimation(.easeOut(duration: 0.28)) { burstOpacity = 0 }
            try? await Task.sleep(for: .milliseconds(120))

            // Switch to reveal screen
            packResults = results

            // Reveal cards one by one
            for i in 0..<results.count {
                try? await Task.sleep(for: .milliseconds(440))
                withAnimation(.spring(response: 0.42, dampingFraction: 0.58)) {
                    revealedCount = i + 1
                }
            }

            try? await Task.sleep(for: .milliseconds(380))
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                showButtons = true
            }
            isOpening = false
        }
    }

    func resetAndOpen() {
        packResults = nil
        revealedCount = 0
        showButtons = false
        packScale = 1.0
        packOpacity = 1.0
        burstOpacity = 0
        shakeOffset = 0
        isOpening = false

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(280))
            openPack()
        }
    }
}

// MARK: - Sealed Pack Card

struct PackCardView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .fill(LinearGradient(
                    colors: [Color(red: 0.52, green: 0.08, blue: 0.88),
                             Color(red: 0.28, green: 0.04, blue: 0.60)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 190, height: 270)
                .shadow(color: Color(red: 0.55, green: 0.15, blue: 1.0).opacity(0.55),
                        radius: 22, x: 0, y: 12)

            // Gold border
            RoundedRectangle(cornerRadius: 26)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.88, blue: 0.22),
                                 Color(red: 0.95, green: 0.52, blue: 0.04)],
                        startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 3)
                .frame(width: 190, height: 270)

            // Inner shine
            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.18), .clear],
                    startPoint: .topLeading, endPoint: .center))
                .frame(width: 182, height: 262)

            VStack(spacing: 10) {
                Text("LUCKY")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 1, green: 0.90, blue: 0.30))
                    .tracking(6)

                Text("BAG")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1, green: 0.92, blue: 0.30),
                                     Color(red: 1, green: 0.62, blue: 0.10)],
                            startPoint: .top, endPoint: .bottom))

                Text("?")
                    .font(.system(size: 80, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.88))
                    .shadow(color: .white.opacity(0.3), radius: 8)

                Text("1,000 pts")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))

                Text("★  ★  ★")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 1, green: 0.85, blue: 0.22))
            }
        }
    }
}

// MARK: - Revealed Animal Card

struct AnimalPackCard: View {
    let result: PackResult

    private var rarity: AnimalRarity { result.rarity }

    var body: some View {
        VStack(spacing: 8) {
            AnimalCharacterView(animal: result.animal, size: 78, mood: .happy)
                .drawingGroup()

            Text(result.animal.name)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            // Rarity row
            HStack(spacing: 3) {
                Text(rarity.stars)
                    .font(.system(size: 9))
                    .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.10))
                Text(rarity.label)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(rarity.borderColor)
            }

            // NEW / DUP badge
            Text(result.isNew ? "NEW!" : "DUP")
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(result.isNew
                              ? Color(red: 0.10, green: 0.82, blue: 0.42)
                              : Color.white.opacity(0.22))
                )
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.10, green: 0.07, blue: 0.24))
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        LinearGradient(
                            colors: [rarity.borderColor, rarity.glowColor],
                            startPoint: .top, endPoint: .bottom),
                        lineWidth: 2.5)
            }
        )
        .shadow(color: rarity.glowColor.opacity(0.55), radius: 12, x: 0, y: 6)
        .frame(maxWidth: 115)
    }
}
