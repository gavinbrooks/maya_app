import SwiftUI

enum AnimalType: String, CaseIterable, Codable {
    case redPanda  = "red_panda"
    case capybara  = "capybara"
    case axolotl   = "axolotl"
    case otter     = "otter"
    case panda     = "panda"
    case koala     = "koala"
    case tigerCub  = "tiger_cub"
    case sloth     = "sloth"
    case hedgehog  = "hedgehog"
    case sealPup   = "seal_pup"
    case fawn      = "fawn"
    case hamster   = "hamster"

    var name: String {
        switch self {
        case .redPanda:  return "Red Panda"
        case .capybara:  return "Capybara"
        case .axolotl:   return "Axolotl"
        case .otter:     return "Otter"
        case .panda:     return "Panda"
        case .koala:     return "Koala"
        case .tigerCub:  return "Tiger Cub"
        case .sloth:     return "Sloth"
        case .hedgehog:  return "Hedgehog"
        case .sealPup:   return "Seal Pup"
        case .fawn:      return "Fawn"
        case .hamster:   return "Hamster"
        }
    }
}

enum CharacterMood {
    case neutral, happy, sad, thinking
}

struct AnimalCharacterView: View {
    let animal: AnimalType
    let size: CGFloat
    var mood: CharacterMood = .neutral

    var body: some View {
        Image(animal.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .scaleEffect(moodScale)
            .rotationEffect(moodRotation)
            .animation(.easeInOut(duration: 0.3), value: mood)
    }

    private var moodScale: CGFloat {
        switch mood {
        case .happy:   return 1.08
        case .sad:     return 0.94
        default:       return 1.0
        }
    }

    private var moodRotation: Angle {
        switch mood {
        case .thinking: return .degrees(-6)
        default:        return .degrees(0)
        }
    }
}
