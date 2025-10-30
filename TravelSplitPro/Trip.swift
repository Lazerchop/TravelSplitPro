import Foundation
import SwiftData

@Model
final class Trip {
    var name: String
    var themeIcon: String
    var participants: [String]
    var baseCurrency: String = "USD"  // ← ТІЛЬКИ ЦЕЙ РЯДОК ЗМІНИВСЯ
    var isCompleted: Bool
    var creationDate: Date
    
    @Relationship(deleteRule: .cascade)
    var expenses: [Expense] = []
    
    init(name: String,
         themeIcon: String,
         participants: [String],
         baseCurrency: String,
         isCompleted: Bool = false,
         creationDate: Date = Date()
    ) {
        self.name = name
        self.themeIcon = themeIcon
        self.participants = participants
        self.baseCurrency = baseCurrency
        self.isCompleted = isCompleted
        self.creationDate = creationDate
    }
}
