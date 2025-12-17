import Foundation

struct HistoricalEvent: Identifiable, Codable {
    let id = UUID()
    let title: String
    let date: String
    let description: String
    let year: Int
    
    var displayDate: String {
        return "\(date) (\(year))"
    }
    
    var formattedYear: String {
        return String(year)
    }
}

// Для декодування з Wikipedia API
extension HistoricalEvent {
    init(from onThisDayEvent: OnThisDayResponse.OnThisDayEvent, date: String) {
        self.title = onThisDayEvent.text
        self.date = date
        self.description = onThisDayEvent.pages?.first?.extract ?? onThisDayEvent.text
        self.year = onThisDayEvent.year
    }
}
