import SwiftUI

struct EventDetailView: View {
    let event: HistoricalEvent
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    @State private var isSharing = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Заголовок з роком
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(event.formattedYear)
                            .font(.system(size: settingsManager.fontSize.size(for: 28), weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(10)
                        
                        Spacer()
                        
                        // Кнопка улюбленого
                        Button(action: {
                            withAnimation {
                                favoritesManager.toggleFavorite(event)
                            }
                        }) {
                            Image(systemName: favoritesManager.isFavorite(event) ? "star.fill" : "star")
                                .font(.system(size: settingsManager.fontSize.size(for: 24)))
                                .foregroundColor(favoritesManager.isFavorite(event) ? .yellow : .gray)
                        }
                    }
                    
                    Text(event.displayDate)
                        .font(.system(size: settingsManager.fontSize.size(for: 14)))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                // Назва події
                VStack(alignment: .leading, spacing: 8) {
                    Text("Подія")
                        .font(.system(size: settingsManager.fontSize.size(for: 12)))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(event.title)
                        .font(.system(size: settingsManager.fontSize.size(for: 22), weight: .bold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Divider()
                
                // Опис події
                VStack(alignment: .leading, spacing: 12) {
                    Text("Детальний опис")
                        .font(.system(size: settingsManager.fontSize.size(for: 18), weight: .semibold))
                    
                    Text(event.description)
                        .font(.system(size: settingsManager.fontSize.size(for: 17)))
                        .lineSpacing(6)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                // Кнопка поділитися
                Button(action: { isSharing = true }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Поділитися")
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: settingsManager.fontSize.size(for: 17)))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.top, 8)
                
                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isSharing) {
            ShareSheet(items: [
                """
                📅 \(event.title) (\(event.year))
                
                \(event.description)
                
                Дата: \(event.displayDate)
                """
            ])
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    let settings = SettingsManager()
    return NavigationView {
        EventDetailView(
            event: HistoricalEvent(
                title: "Високадка на Місяці",
                date: "20/07",
                description: "20 липня 1969 року американський астронавт Нейл Армстронг став першою людиною, яка ступила на поверхню Місяця в рамках місії Apollo 11.",
                year: 1969
            ),
            favoritesManager: FavoritesManager(),
            settingsManager: settings
        )
    }
}
