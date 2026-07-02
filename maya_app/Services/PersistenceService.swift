import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    private let profileKey = "playerProfile"

    func saveProfile(_ profile: PlayerProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: profileKey)
        }
    }

    func loadProfile() -> PlayerProfile {
        guard let data = UserDefaults.standard.data(forKey: profileKey),
              let profile = try? JSONDecoder().decode(PlayerProfile.self, from: data) else {
            return PlayerProfile()
        }
        return profile
    }

    func resetProfile() {
        UserDefaults.standard.removeObject(forKey: profileKey)
    }
}
