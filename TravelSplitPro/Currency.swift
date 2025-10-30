import Foundation

// Визначаємо структуру Currency.
// Оскільки ми виправили ForEach через 'id: \.code',
// нам не обов'язково додавати 'Identifiable',
// але це вважається гарною практикою.
struct Currency {
    let code: String
    let symbol: String
    
    // Статична властивість 'samples', яку ви використовуєте
    static let samples: [Currency] = [
        Currency(code: "USD", symbol: "$"),
        Currency(code: "EUR", symbol: "€"),
        Currency(code: "UAH", symbol: "₴"),
        Currency(code: "PLN", symbol: "zł"),
        Currency(code: "GBP", symbol: "£")
        // ... можете додати інші потрібні валюти
    ]
}
