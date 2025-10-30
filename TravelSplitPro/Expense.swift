import Foundation
import SwiftData
import SwiftUI

@Model
class Expense {
    var descriptionText: String
    var amount: Double
    var payer: String
    var participants: [String]
    var date: Date
    var category: String
    var currency: String = "UAH"
    var exchangeRate: Double = 1.0
    
    @Relationship(inverse: \Trip.expenses) var trip: Trip?
    
    init(descriptionText: String,
         amount: Double,
         payer: String,
         participants: [String],
         date: Date,
         category: String,
         currency: String = "UAH",
         exchangeRate: Double = 1.0) {
        
        self.descriptionText = descriptionText
        self.amount = amount
        self.payer = payer
        self.participants = participants
        self.date = date
        self.category = category
        self.currency = currency
        self.exchangeRate = exchangeRate
    }
    
    var convertedAmount: Double {
        return amount * exchangeRate
    }
}

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case food
    case transport
    case housing
    case entertainment
    case other
    case settlement
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .food: return "🍔"
        case .transport: return "🚕"
        case .housing: return "🏠"
        case .entertainment: return "🍿"
        case .other: return "🛍️"
        case .settlement: return "💸"
        }
    }
}
