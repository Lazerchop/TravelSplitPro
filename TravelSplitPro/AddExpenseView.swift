import SwiftUI
import SwiftData

struct AddExpenseView: View {
    var trip: Trip
    
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var description: String = ""
    @State private var amount: String = ""
    @State private var selectedPayer: String
    @State private var selectedCategory: ExpenseCategory = .other
    
    @State private var selectedCurrencyCode: String
    @State private var exchangeRate: String = "1.0"
    private let currencies = Currency.samples
    
    var needsExchangeRate: Bool {
        selectedCurrencyCode != trip.baseCurrency
    }
    
    init(trip: Trip) {
        self.trip = trip
        self._selectedPayer = State(initialValue: trip.participants.first ?? "")
        self._selectedCurrencyCode = State(initialValue: trip.baseCurrency)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("expense_info")) {
                    TextField("description_placeholder", text: $description)
                    TextField("amount", text: $amount)
                        .keyboardType(.decimalPad)
                }
                
                Section(header: Text("expense_currency")) {
                    Picker("expense_currency", selection: $selectedCurrencyCode) {
                        ForEach(currencies, id: \.code) { currency in
                            Text("\(currency.symbol) \(currency.code)").tag(currency.code)
                        }
                    }
                    .pickerStyle(.automatic)
                    
                    if needsExchangeRate {
                        TextField("exchange_rate", text: $exchangeRate)
                            .keyboardType(.decimalPad)
                            .onAppear {
                                self.exchangeRate = ""
                            }
                        Text(String(format: NSLocalizedString("exchange_rate_prompt", comment: ""), selectedCurrencyCode, "...", trip.baseCurrency))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("category")) {
                    Picker("category", selection: $selectedCategory) {
                        ForEach(ExpenseCategory.allCases, id: \.self) { category in
                            HStack {
                                Text(category.icon)
                                Text(LocalizedStringKey(category.rawValue))
                            }
                            .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section(header: Text("who_paid")) {
                    Picker("who_paid", selection: $selectedPayer) {
                        ForEach(trip.participants, id: \.self) { participant in
                            Text(participant).tag(participant)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle(Text("new_expense"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("save") {
                        saveExpense()
                    }
                    .disabled(description.isEmpty || amount.isEmpty || (needsExchangeRate && exchangeRate.isEmpty))
                }
            }
        }
    }
    
    func saveExpense() {
        print("🟢 === ЗБЕРЕЖЕННЯ ВИТРАТИ ===")
        print("🟢 Опис: '\(description)'")
        print("🟢 Сума (рядок): '\(amount)'")
        
        guard let amountValue = Double(amount.replacingOccurrences(of: ",", with: ".")) else {
            print("❌ Не вдалося конвертувати суму!")
            return
        }
        
        print("🟢 Сума (число): \(amountValue)")
        
        let finalExchangeRate: Double
        if needsExchangeRate {
            guard let rateValue = Double(exchangeRate.replacingOccurrences(of: ",", with: ".")) else {
                print("❌ Не вдалося конвертувати курс обміну!")
                return
            }
            finalExchangeRate = rateValue
        } else {
            finalExchangeRate = 1.0
        }
        
        print("🟢 Курс: \(finalExchangeRate)")
        print("🟢 Платник: \(selectedPayer)")
        print("🟢 Учасники: \(trip.participants)")
        print("🟢 Категорія: \(selectedCategory.rawValue)")
        print("🟢 Валюта: \(selectedCurrencyCode)")
        
        let newExpense = Expense(
            descriptionText: description,
            amount: amountValue,
            payer: selectedPayer,
            participants: trip.participants,
            date: Date(),
            category: selectedCategory.rawValue,
            currency: selectedCurrencyCode,
            exchangeRate: finalExchangeRate
        )
        
        print("🟢 Витрата створена")
        
        modelContext.insert(newExpense)
        print("🟢 Витрата вставлена в modelContext")
        
        trip.expenses.append(newExpense)
        print("🟢 Витрата додана до подорожі")
        print("🟢 Всього витрат в подорожі: \(trip.expenses.count)")
        
        do {
            try modelContext.save()
            print("✅ Витрата ЗБЕРЕЖЕНА!")
        } catch {
            print("❌ Помилка збереження: \(error)")
        }
        
        print("🟢 === КІНЕЦЬ ЗБЕРЕЖЕННЯ ===")
        
        dismiss()
    }
}
