import SwiftUI

// MARK: - Settings Manager з збереженням
class SettingsManager: ObservableObject {
    @Published var colorScheme: AppColorScheme {
        didSet {
            UserDefaults.standard.set(colorScheme.rawValue, forKey: "colorScheme")
        }
    }
    
    @Published var fontSize: FontSize {
        didSet {
            UserDefaults.standard.set(fontSize.rawValue, forKey: "fontSize")
        }
    }
    
    init() {
        // Завантаження збережених налаштувань
        if let savedColorScheme = UserDefaults.standard.string(forKey: "colorScheme"),
           let scheme = AppColorScheme(rawValue: savedColorScheme) {
            self.colorScheme = scheme
        } else {
            self.colorScheme = .system
        }
        
        if let savedFontSize = UserDefaults.standard.string(forKey: "fontSize"),
           let size = FontSize(rawValue: savedFontSize) {
            self.fontSize = size
        } else {
            self.fontSize = .medium
        }
    }
    
    enum AppColorScheme: String, CaseIterable {
        case light = "Світла"
        case dark = "Темна"
        case system = "Системна"
        
        var colorScheme: ColorScheme? {
            switch self {
            case .light: return .light
            case .dark: return .dark
            case .system: return nil
            }
        }
    }
    
    enum FontSize: String, CaseIterable {
        case small = "Малий"
        case medium = "Середній"
        case large = "Великий"
        
        func size(for baseSize: CGFloat) -> CGFloat {
            switch self {
            case .small: return baseSize * 0.9
            case .medium: return baseSize
            case .large: return baseSize * 1.15
            }
        }
    }
}

struct ContentView: View {
    @ObservedObject var viewModel: HistoryViewModel
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    @State private var showingDatePicker = false
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Селектор дати
                    ScrollView {
                        VStack(spacing: 0) {
                            DateSelectorView(
                                selectedDate: $viewModel.selectedDate,
                                showingDatePicker: $showingDatePicker,
                                settingsManager: settingsManager
                            ) {
                                Task {
                                    await viewModel.loadEvents(for: viewModel.selectedDate)
                                }
                            }
                            
                            // Список подій
                            if viewModel.isLoading {
                                ProgressView("Завантаження подій...")
                                    .font(.system(size: settingsManager.fontSize.size(for: 17)))
                                    .progressViewStyle(.circular)
                                    .padding(.top, 40)
                            } else if let error = viewModel.errorMessage {
                                ErrorView(message: error, settingsManager: settingsManager) {
                                    Task {
                                        await viewModel.refresh()
                                    }
                                }
                                .padding(.top, 20)
                            } else if viewModel.events.isEmpty {
                                EmptyStateView(settingsManager: settingsManager)
                                    .padding(.top, 20)
                            } else {
                                LazyVStack(spacing: 0) {
                                    ForEach(viewModel.events) { event in
                                        NavigationLink(destination: EventDetailView(
                                            event: event,
                                            favoritesManager: favoritesManager,
                                            settingsManager: settingsManager
                                        )) {
                                            EventCardView(
                                                event: event,
                                                isFavorite: favoritesManager.isFavorite(event),
                                                settingsManager: settingsManager
                                            ) {
                                                favoritesManager.toggleFavorite(event)
                                            }
                                            .padding(.horizontal)
                                            .padding(.vertical, 8)
                                        }
                                        .buttonStyle(.plain)
                                        
                                        if event.id != viewModel.events.last?.id {
                                            Divider()
                                                .padding(.horizontal)
                                        }
                                    }
                                }
                                .padding(.top, 8)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Вікіпедія")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.refresh()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView(settingsManager: settingsManager)
            }
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(settingsManager.colorScheme.colorScheme)
    }
    
    private var backgroundColor: Color {
        switch settingsManager.colorScheme {
        case .light, .system:
            return Color(red: 0.9, green: 0.95, blue: 1.0)
        case .dark:
            return Color(red: 0.05, green: 0.08, blue: 0.12)
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject var settingsManager: SettingsManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Тема оформлення")) {
                    Picker("Тема", selection: $settingsManager.colorScheme) {
                        ForEach(SettingsManager.AppColorScheme.allCases, id: \.self) { scheme in
                            Text(scheme.rawValue).tag(scheme)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Розмір шрифта")) {
                    Picker("Розмір", selection: $settingsManager.fontSize) {
                        ForEach(SettingsManager.FontSize.allCases, id: \.self) { size in
                            Text(size.rawValue).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Приклад")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Заголовок події")
                            .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                        Text("Це приклад опису історичної події з налаштованим розміром шрифта.")
                            .font(.system(size: settingsManager.fontSize.size(for: 15)))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Налаштування")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Date Selector View (ОНОВЛЕНО)
struct DateSelectorView: View {
    @Binding var selectedDate: Date
    @Binding var showingDatePicker: Bool
    @ObservedObject var settingsManager: SettingsManager
    let onDateChanged: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: {
                withAnimation {
                    showingDatePicker.toggle()
                }
            }) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .font(.system(size: settingsManager.fontSize.size(for: 17)))
                    Text(selectedDate.formatted(date: .long, time: .omitted))
                        .foregroundColor(.primary)
                        .font(.system(size: settingsManager.fontSize.size(for: 17)))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(showingDatePicker ? 180 : 0))
                        .animation(.easeInOut, value: showingDatePicker)
                        .font(.system(size: settingsManager.fontSize.size(for: 17)))
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
            .padding(.horizontal)
            
            if showingDatePicker {
                DatePicker(
                    "",
                    selection: $selectedDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding(.horizontal)
                .onChange(of: selectedDate) { _ in
                    onDateChanged()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.vertical)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    @ObservedObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: settingsManager.fontSize.size(for: 60)))
                .foregroundColor(.gray)
            Text("Немає подій для цієї дати")
                .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                .foregroundColor(.gray)
            Text("Спробуйте вибрати іншу дату")
                .font(.system(size: settingsManager.fontSize.size(for: 15)))
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    @ObservedObject var settingsManager: SettingsManager
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: settingsManager.fontSize.size(for: 60)))
                .foregroundColor(.orange)
            Text("Помилка")
                .font(.system(size: settingsManager.fontSize.size(for: 22), weight: .bold))
            Text(message)
                .font(.system(size: settingsManager.fontSize.size(for: 17)))
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            Button(action: retry) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Спробувати знову")
                }
                .font(.system(size: settingsManager.fontSize.size(for: 17)))
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

#Preview {
    let settings = SettingsManager()
    ContentView(
        viewModel: HistoryViewModel(),
        favoritesManager: FavoritesManager(),
        settingsManager: settings
    )
}
