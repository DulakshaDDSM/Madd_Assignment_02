import Foundation
import Combine

final class FavoritesManager: ObservableObject {
    static let shared = FavoritesManager()
    @Published private(set) var favorites: Set<UUID> = []
    private let storageKey = "favorite_spot_ids"

    private init() {
        load()
    }

    func isFavorite(id: UUID?) -> Bool {
        guard let id else { return false }
        return favorites.contains(id)
    }

    func toggle(id: UUID?) {
        guard let id else { return }
        if favorites.contains(id) {
            favorites.remove(id)
        } else {
            favorites.insert(id)
        }
        persist()
    }

    private func load() {
        if let data = UserDefaults.standard.array(forKey: storageKey) as? [String] {
            let ids = data.compactMap { UUID(uuidString: $0) }
            favorites = Set(ids)
        }
    }

    private func persist() {
        let data = favorites.map { $0.uuidString }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
