import SwiftUI

// MARK: - Main Content View (оновлений)
struct MainContentView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @StateObject private var favoritesManager = FavoritesManager()
    @StateObject private var settingsManager = SettingsManager()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MainEventsView(
                viewModel: viewModel,
                favoritesManager: favoritesManager,
                settingsManager: settingsManager
            )
            .tabItem {
                Label("Події", systemImage: "calendar.badge.clock")
            }
            .tag(0)
            
            SearchByDateView(
                favoritesManager: favoritesManager,
                settingsManager: settingsManager
            )
            .tabItem {
                Label("Пошук", systemImage: "calendar.badge.plus")
            }
            .tag(1)
            
            FavoritesView(
                favoritesManager: favoritesManager,
                settingsManager: settingsManager
            )
            .tabItem {
                Label("Улюблені", systemImage: "star.fill")
            }
            .tag(2)
        }
        .preferredColorScheme(settingsManager.colorScheme.colorScheme)
        .task {
            await viewModel.loadTodayEvents()
        }
    }
}

// MARK: - Main Events View (всі події з усіх років)
struct MainEventsView: View {
    @ObservedObject var viewModel: HistoryViewModel
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Список подій
                        if viewModel.isLoading {
                            ProgressView("Завантаження подій...")
                                .font(.system(size: settingsManager.fontSize.size(for: 17)))
                                .progressViewStyle(.circular)
                                .padding(.top, 40)
                        } else if let error = viewModel.errorMessage {
                            ErrorView(message: error, settingsManager: settingsManager) {
                                Task {
                                    await viewModel.loadTodayEvents()
                                }
                            }
                            .padding(.top, 20)
                        } else if viewModel.events.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "book.closed")
                                    .font(.system(size: settingsManager.fontSize.size(for: 60)))
                                    .foregroundColor(.gray)
                                Text("Події завантажуються")
                                    .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, minHeight: 200)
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
                            await viewModel.loadTodayEvents()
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

// MARK: - Search By Date View (з роком)
struct SearchByDateView: View {
    @StateObject private var searchViewModel = HistoryViewModel()
    @ObservedObject var favoritesManager: FavoritesManager
    @ObservedObject var settingsManager: SettingsManager
    @State private var showingDatePicker = false
    
    var filteredEvents: [HistoricalEvent] {
        let calendar = Calendar.current
        let selectedYear = calendar.component(.year, from: searchViewModel.selectedDate)
        
        // Фільтруємо події тільки за обраним роком
        return searchViewModel.events.filter { event in
            event.year == selectedYear
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                backgroundColor
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 0) {
                            // Селектор дати з роком
                            DateSelectorWithYearView(
                                selectedDate: $searchViewModel.selectedDate,
                                showingDatePicker: $showingDatePicker,
                                settingsManager: settingsManager
                            ) {
                                Task {
                                    await searchViewModel.loadEvents(for: searchViewModel.selectedDate)
                                }
                            }
                            
                            // Список подій
                            if searchViewModel.isLoading {
                                ProgressView("Завантаження подій...")
                                    .font(.system(size: settingsManager.fontSize.size(for: 17)))
                                    .progressViewStyle(.circular)
                                    .padding(.top, 40)
                            } else if let error = searchViewModel.errorMessage {
                                ErrorView(message: error, settingsManager: settingsManager) {
                                    Task {
                                        await searchViewModel.refresh()
                                    }
                                }
                                .padding(.top, 20)
                            } else if filteredEvents.isEmpty {
                                EmptyStateByYearView(
                                    selectedDate: searchViewModel.selectedDate,
                                    settingsManager: settingsManager
                                )
                                .padding(.top, 20)
                            } else {
                                LazyVStack(spacing: 0) {
                                    ForEach(filteredEvents) { event in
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
                                        
                                        if event.id != filteredEvents.last?.id {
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
            .navigationTitle("Пошук по даті")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await searchViewModel.refresh()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(searchViewModel.isLoading)
                }
            }
        }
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

// MARK: - Date Selector With Year View
struct DateSelectorWithYearView: View {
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
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedDate.formatted(date: .long, time: .omitted))
                            .foregroundColor(.primary)
                            .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                        
                        Text("День і місяць: \(formattedDayMonth)")
                            .foregroundColor(.secondary)
                            .font(.system(size: settingsManager.fontSize.size(for: 14)))
                    }
                    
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
                    in: Date(timeIntervalSince1970: -2208988800)...Date(), // від 1900 року до сьогодні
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
    
    private var formattedDayMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM"
        formatter.locale = Locale(identifier: "uk")
        return formatter.string(from: selectedDate)
    }
}

// MARK: - Empty State By Year View
struct EmptyStateByYearView: View {
    let selectedDate: Date
    @ObservedObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: settingsManager.fontSize.size(for: 60)))
                .foregroundColor(.gray)
            
            Text("Немає подій для цієї дати")
                .font(.system(size: settingsManager.fontSize.size(for: 17), weight: .semibold))
                .foregroundColor(.gray)
            
            Text("Для \(formattedDate) не знайдено історичних подій у Вікіпедії")
                .font(.system(size: settingsManager.fontSize.size(for: 15)))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Text("Спробуйте вибрати іншу дату або рік")
                .font(.system(size: settingsManager.fontSize.size(for: 14)))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "uk")
        return formatter.string(from: selectedDate)
    }
}

#Preview {
    MainContentView()
}
