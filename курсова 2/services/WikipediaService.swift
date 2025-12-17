import Foundation

class WikipediaService {
    static let shared = WikipediaService()
    
    private let baseURL = "https://api.wikimedia.org/feed/v1/wikipedia"
    private let summaryURL = "https://en.wikipedia.org/api/rest_v1/page/summary"
    
    private init() {}
    
    // Отримання подій "On This Day" - ВСІ ПОДІЇ БЕЗ ОБМЕЖЕНЬ
    func fetchOnThisDay(month: Int, day: Int) async throws -> [HistoricalEvent] {
        let urlString = "\(baseURL)/en/onthisday/events/\(month)/\(day)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        let onThisDayResponse = try decoder.decode(OnThisDayResponse.self, from: data)
        
        let dateString = String(format: "%02d/%02d", day, month)
        
        
        return onThisDayResponse.events?.map { event in
            HistoricalEvent(from: event, date: dateString)
        } ?? []
    }
    
    // Отримання деталей сторінки
    func fetchPageSummary(title: String) async throws -> String {
        let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? title
        let urlString = "\(summaryURL)/\(encodedTitle)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let summary = try JSONDecoder().decode(PageSummary.self, from: data)
        
        return summary.extract
    }
    
    // Отримання подій за сьогоднішню дату
    func fetchTodayEvents() async throws -> [HistoricalEvent] {
        let today = Date()
        let calendar = Calendar.current
        let month = calendar.component(.month, from: today)
        let day = calendar.component(.day, from: today)
        
        return try await fetchOnThisDay(month: month, day: day)
    }
}
