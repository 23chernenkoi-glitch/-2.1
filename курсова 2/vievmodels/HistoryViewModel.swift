import Foundation
import SwiftUI

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var events: [HistoricalEvent] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedDate = Date()
    
    private let service = WikipediaService.shared
    
    func loadTodayEvents() async {
        isLoading = true
        errorMessage = nil
        
        do {
            events = try await service.fetchTodayEvents()
            isLoading = false
        } catch {
            errorMessage = "Помилка завантаження: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    func loadEvents(for date: Date) async {
        isLoading = true
        errorMessage = nil
        selectedDate = date
        
        let calendar = Calendar.current
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        
        do {
            events = try await service.fetchOnThisDay(month: month, day: day)
            isLoading = false
        } catch {
            errorMessage = "Помилка завантаження: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    func refresh() async {
        await loadEvents(for: selectedDate)
    }
    
    func clearError() {
        errorMessage = nil
    }
}
