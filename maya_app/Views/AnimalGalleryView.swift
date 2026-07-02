import SwiftUI

// DEBUG VIEW — remove before release
struct AnimalGalleryView: View {
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.08, blue: 0.28),
                         Color(red: 0.06, green: 0.04, blue: 0.16)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("ALL ANIMALS")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.top, 24)
                    .padding(.bottom, 20)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(AnimalType.allCases, id: \.rawValue) { animal in
                            AnimalGalleryCell(animal: animal)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

private struct AnimalGalleryCell: View {
    let animal: AnimalType
    @State private var mood: CharacterMood = .neutral

    var rarity: AnimalRarity { AnimalRarity.of(animal) }

    var body: some View {
        VStack(spacing: 8) {
            AnimalCharacterView(animal: animal, size: 90, mood: mood)
                .onTapGesture { cycleMood() }

            Text(animal.name)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            HStack(spacing: 3) {
                Text(rarity.stars)
                    .font(.system(size: 9))
                    .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.10))
                Text(rarity.label)
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .foregroundStyle(rarity.borderColor)
            }

            Text(animal.rawValue)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white.opacity(0.07))
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(rarity.borderColor.opacity(0.5), lineWidth: 1.5)
            }
        )
    }

    private func cycleMood() {
        let moods: [CharacterMood] = [.neutral, .happy, .thinking, .sad]
        let current = moods.firstIndex(where: {
            switch ($0, mood) {
            case (.neutral, .neutral), (.happy, .happy),
                 (.thinking, .thinking), (.sad, .sad): return true
            default: return false
            }
        }) ?? 0
        withAnimation { mood = moods[(current + 1) % moods.count] }
    }
}
