import Foundation

struct Task: Identifiable, Codable {
    
    // MARK: properties
    
    let id: UUID
    var name: String
    var notes: String?
    var repeatDays: Set<Int>
    
    // completion history (yyyy-MM-dd : completed)
    var completionHistory: [String: Bool]
    
    // creation timestamp (prevents false pending history)
    var createdAt: Date
    
    
    // MARK: init
    
    init(
        id: UUID = UUID(),
        name: String,
        notes: String?,
        repeatDays: Set<Int>,
        completionHistory: [String: Bool] = [:],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.repeatDays = repeatDays
        self.completionHistory = completionHistory
        self.createdAt = createdAt
    }
    
    
    // MARK: version compatibility
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case notes
        case repeatDays
        case completionHistory
        case createdAt
    }
    
    
    // supports loading older json before update
    
    init(from decoder: Decoder) throws {
        
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        repeatDays = try container.decode(Set<Int>.self, forKey: .repeatDays)
        
        completionHistory =
            try container.decodeIfPresent([String: Bool].self, forKey: .completionHistory) ?? [:]
        
        createdAt =
            try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
    }
}
