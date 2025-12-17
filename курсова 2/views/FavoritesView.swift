import SwiftUI

struct FavoritesView: View {
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            Group {
                if favoritesManager.favorites.isEmpty {
                    EmptyFavoritesView(settingsManager: settingsManager)
                } else {
                    FavoritesList(
                        favoritesManager: favoritesManager,
                        settingsManager: settingsManager
                    )
                }
            }
            .navigationTitle("Улюблені")
            .toolbar {
                if !favoritesManager.favorites.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
            .alert("Очистити улюблені?", isPresented: $showingDeleteAlert) {
                Button("Скасувати", role: .cancel) {}
                Button("Очистити", role: .destructive) {
                    withAnimation {
                        favoritesManager.clearAllFavorites()
                    }
                }
            } message: {
                Text("Всі улюблені події будуть видалені. Цю дію неможливо скасувати.")
            }
        }
    }
}

// MARK: - Empty Favorites View
struct EmptyFavoritesView: View {
    @ObservedObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.slash")
                .font(.system(size: settingsManager.fontSize.size(for: 70)))
                .foregroundColor(.gray)
            
            Text("Немає улюблених подій")
                .font(.system(size: settingsManager.fontSize.size(for: 22), weight: .bold))
                .foregroundColor(.primary)
            
            Text("Додайте події в улюблені, щоб побачити їх тут")
                .font(.system(size: settingsManager.fontSize.size(for: 17)))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - Favorites List
struct FavoritesList: View {
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    
    var body: some View {
        List {
            ForEach(favoritesManager.favorites) { event in
                NavigationLink(destination: EventDetailView(
                    event: event,
                    favoritesManager: favoritesManager,
                    settingsManager: settingsManager
                )) {
                    EventCardView(
                        event: event,
                        isFavorite: true,
                        settingsManager: settingsManager
                    ) {
                        withAnimation {
                            favoritesManager.toggleFavorite(event)
                        }
                    }
                }
            }
            .onDelete { indexSet in
                indexSet.forEach { index in
                    let event = favoritesManager.favorites[index]
                    withAnimation {
                        favoritesManager.toggleFavorite(event)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

#Preview {
    let settings = SettingsManager()
    return FavoritesView(
        favoritesManager: FavoritesManager(),
        settingsManager: settings
    )
}
