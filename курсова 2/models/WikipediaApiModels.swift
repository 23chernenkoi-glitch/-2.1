import Foundation

// Модель для "On This Day" API
struct OnThisDayResponse: Codable {
    let events: [OnThisDayEvent]?
    let births: [OnThisDayEvent]?
    let deaths: [OnThisDayEvent]?
    
    struct OnThisDayEvent: Codable {
        let text: String
        let year: Int
        let pages: [Page]?
        
        struct Page: Codable {
            let title: String
            let extract: String?
            let thumbnail: Thumbnail?
            
            struct Thumbnail: Codable {
                let source: String
            }
        }
    }
}

// Модель для Page Summary API
struct PageSummary: Codable {
    let title: String
    let extract: String
    let description: String?
    let timestamp: String?
}
