import SwiftUI

struct EventCardView: View {
    let event: HistoricalEvent
    let isFavorite: Bool
    @ObservedObject var settingsManager: SettingsManager
    let toggleFavorite: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Заголовок з роком та кнопкою улюбленого
            HStack(alignment: .top) {
                Text(event.formattedYear)
                    .font(.system(size: settingsManager.fontSize.size(for: 12), weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(6)
                
                Spacer()
                
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .foregroundColor(isFavorite ? .yellow : .gray)
                        .font(.system(size: settingsManager.fontSize.size(for: 20)))
                }
                .buttonStyle(.plain)
            }
            
            // Назва події
            Text(event.title)
                .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
            
            // Опис події
            Text(event.description)
                .font(.system(size: settingsManager.fontSize.size(for: 15)))
                .foregroundColor(.secondary)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    let settings = SettingsManager()
    return List {
        EventCardView(
            event: HistoricalEvent(
                title: "Перша Світова Війна",
                date: "28/07",
                description: "Початок Першої Світової Війни, яка змінила хід історії",
                year: 1914
            ),
            isFavorite: false,
            settingsManager: settings,
            toggleFavorite: {}
        )
        
        EventCardView(
            event: HistoricalEvent(
                title: "Високадка на Місяці",
                date: "20/07",
                description: "Нейл Армстронг став першою людиною на Місяці",
                year: 1969
            ),
            isFavorite: true,
            settingsManager: settings,
            toggleFavorite: {}
        )
    }
}
