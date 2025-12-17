import Foundation
import SwiftUI

class FavoritesManager: ObservableObject {
    @Published private(set) var favorites: [HistoricalEvent] = []
    
    private let savePath = FileManager.documentDirectory
        .appendingPathComponent("favorites.json")
    
    init() {
        loadFavorites()
    }
    
    func isFavorite(_ event: HistoricalEvent) -> Bool {
        favorites.contains { $0.id == event.id }
    }
    
    func toggleFavorite(_ event: HistoricalEvent) {
        if let index = favorites.firstIndex(where: { $0.id == event.id }) {
            favorites.remove(at: index)
        } else {
            favorites.append(event)
        }
        saveFavorites()
    }
    
    private func saveFavorites() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(favorites)
            try data.write(to: savePath, options: .atomic)
        } catch {
            print("Failed to save favorites: \(error.localizedDescription)")
        }
    }
    
    private func loadFavorites() {
        do {
            let data = try Data(contentsOf: savePath)
            favorites = try JSONDecoder().decode([HistoricalEvent].self, from: data)
        } catch {
            // Файл не існує або пошкоджений - починаємо з порожнього масиву
            favorites = []
        }
    }
    
    func clearAllFavorites() {
        favorites.removeAll()
        saveFavorites()
    }
}

extension FileManager {
    static var documentDirectory: URL {
        FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }
}
