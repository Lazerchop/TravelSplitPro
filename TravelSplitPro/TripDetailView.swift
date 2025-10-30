import SwiftUI
import Charts

struct TripDetailView: View {
    @Bindable var trip: Trip
    
    @State private var isShowingAddExpense = false
    @State private var isShowingCompleteAlert = false
    @State private var isShowingUnsettledAlert = false
    
    @Environment(\.dismiss) var dismiss

    var body: some View {
        List {
            analyticsSection
            balanceSection
            expensesSection
        }
        .navigationTitle(trip.name)
        .overlay {
            if trip.isCompleted {
                Color.black.opacity(0.1).allowsHitTesting(false)
            } else {
                Color.clear
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: checkAndShowCompleteAlert) {
                    Image(systemName: "checkmark.circle.fill")
                }
                .disabled(trip.isCompleted)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { isShowingAddExpense = true }) {
                    Image(systemName: "plus")
                }
                .disabled(trip.isCompleted)
            }
        }
        .sheet(isPresented: $isShowingAddExpense) {
            AddExpenseView(trip: trip)
        }
        .alert("complete_trip_alert_title", isPresented: $isShowingUnsettledAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("complete_trip_alert_message")
        }
        .alert("confirm_complete_title", isPresented: $isShowingCompleteAlert) {
            Button("cancel", role: .cancel) { }
            Button("complete", role: .destructive) {
                completeTrip()
            }
        } message: {
            Text("confirm_complete_message")
        }
    }
    
    // --- СЕКЦІЇ VIEW ---
    
    @ViewBuilder
    var analyticsSection: some View {
        Section(header: Text("analytics")) {
            if trip.expenses.isEmpty {
                Text("add_expense_to_see_analytics")
            } else {
                Chart(getSpendingData()) { data in
                    SectorMark(
                        angle: .value("Сума", data.amount),
                        innerRadius: .ratio(0.618),
                        angularInset: 1.5
                    )
                    .foregroundStyle(by: .value("Категорія", data.category))
                    .cornerRadius(5)
                }
                .chartLegend(position: .bottom, alignment: .center, spacing: 10)
                .frame(height: 250)
            }
        }
    }

    
    @ViewBuilder
    var balanceSection: some View {
        Section(header: Text("balance")) {
            let balances = calculateBalances()
            
            if balances.isEmpty {
                Text("no_expenses_for_balance")
            }
            
            ForEach(balances, id: \.messageKey) { balance in
                HStack {
                    Image(systemName: "arrow.right.arrow.left.circle.fill")
                        .foregroundColor(balance.isSettled ? .green : .orange)
                    
                    balance.localizedMessage
                    
                    Spacer()
                    
                    if balance.isSettled {
                        Text("settled_up")
                            .font(.caption)
                            .foregroundColor(.green)
                    } else {
                        Button(action: {
                            settleDebt(
                                from: balance.debtor,
                                to: balance.creditor,
                                amount: balance.amount
                            )
                        }) {
                            Text("settle")
                        }
                        .buttonStyle(.bordered)
                        .tint(.accentColor)
                        .disabled(trip.isCompleted)
                    }
                }
            }
        }
    }
        
    @ViewBuilder
    var expensesSection: some View {
        Section(header: Text("expenses")) {
            ForEach(trip.expenses.sorted(by: { $0.date > $1.date })) { expense in
                HStack {
                    VStack(alignment: .leading) {
                        Text(expense.descriptionText)
                            .font(.headline)
                        Text(String(format: NSLocalizedString("paid_by", comment: ""), expense.payer))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("\(String(format: "%.2f", expense.amount)) грн")
                            .font(.headline)
                        
                        Text((ExpenseCategory(rawValue: expense.category) ?? .other).icon)
                            .font(.caption)
                            .padding(4)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(5)
                    }
                }
            }
            .onDelete(perform: deleteExpense)
            .disabled(trip.isCompleted)
        }
    }
    
    // --- ФУНКЦІЇ ---
    
    func settleDebt(from debtor: String, to creditor: String, amount: Double) {
        // ✅ ВИПРАВЛЕНО: Простий опис замість локалізованого ключа
        let description = "\(debtor) -> \(creditor)"
        
        let settlementExpense = Expense(
            descriptionText: description,
            amount: amount,
            payer: debtor,
            participants: [creditor],
            date: Date(),
            category: ExpenseCategory.settlement.rawValue,
            currency: trip.baseCurrency,
            exchangeRate: 1.0
        )
        
        trip.expenses.append(settlementExpense)
    }
    
    func checkAndShowCompleteAlert() {
        let balances = calculateBalances()
        let hasUnsettledDebts = balances.contains(where: { !$0.isSettled })
        
        if hasUnsettledDebts {
            isShowingUnsettledAlert = true
        } else {
            isShowingCompleteAlert = true
        }
    }
    
    func completeTrip() {
        trip.isCompleted = true
        dismiss()
    }
    
    func deleteExpense(at offsets: IndexSet) {
        let sortedExpenses = trip.expenses.sorted(by: { $0.date > $1.date })
        for index in offsets {
            let expenseToDelete = sortedExpenses[index]
            if let originalIndex = trip.expenses.firstIndex(of: expenseToDelete) {
                trip.expenses.remove(at: originalIndex)
            }
        }
    }
    
    struct SpendingData: Identifiable {
        var id: String { category }
        let category: String
        var amount: Double
    }
    
    func getSpendingData() -> [SpendingData] {
        var spendingByCategory: [ExpenseCategory: Double] = [:]
        
        for expense in trip.expenses {
            let category = ExpenseCategory(rawValue: expense.category) ?? .other
            if category != .settlement {
                let amountInBaseCurrency = expense.amount * expense.exchangeRate
                spendingByCategory[category, default: 0.0] += amountInBaseCurrency
            }
        }
        
        return spendingByCategory.map { (categoryEnum, amount) in
            let categoryString = categoryEnum.icon
            return SpendingData(category: categoryString, amount: amount)
        }
    }

    struct BalanceInfo {
        let messageKey: String
        let localizedMessage: Text
        let isSettled: Bool
        let debtor: String
        let creditor: String
        let amount: Double
    }
    
    func calculateBalances() -> [BalanceInfo] {
        print("🔵 === ПОЧАТОК РОЗРАХУНКУ БАЛАНСІВ ===")
        print("🔵 Кількість витрат: \(trip.expenses.count)")
        
        var originalBalances: [String: Double] = [:]
        for participant in trip.participants {
            originalBalances[participant] = 0.0
        }
        
        print("🔵 Початкові баланси: \(originalBalances)")
        
        for expense in trip.expenses {
            print("🔵 Обробляємо витрату: \(expense.descriptionText)")
            print("   Сума: \(expense.amount)")
            print("   Платник: \(expense.payer)")
            print("   Учасники: \(expense.participants)")
            print("   Курс: \(expense.exchangeRate)")
            
            let amountInBaseCurrency = expense.amount * expense.exchangeRate
            print("   Сума в базовій валюті: \(amountInBaseCurrency)")
            
            originalBalances[expense.payer]? += amountInBaseCurrency
            print("   Баланс \(expense.payer) після оплати: \(originalBalances[expense.payer] ?? 0)")
            
            guard !expense.participants.isEmpty else {
                print("   ⚠️ Немає учасників!")
                continue
            }
            
            let share = amountInBaseCurrency / Double(expense.participants.count)
            print("   Частка на учасника: \(share)")
            
            for participant in expense.participants {
                originalBalances[participant]? -= share
                print("   Баланс \(participant) після відрахування: \(originalBalances[participant] ?? 0)")
            }
        }
        
        print("🔵 ФІНАЛЬНІ БАЛАНСИ: \(originalBalances)")
        
        var debtors = originalBalances.filter { $0.value < -0.01 }
        var creditors = originalBalances.filter { $0.value > 0.01 }
        
        print("🔵 Боржники: \(debtors)")
        print("🔵 Кредитори: \(creditors)")
        
        var transactions: [BalanceInfo] = []
        
        while !debtors.isEmpty && !creditors.isEmpty {
            guard var (debtorName, debtorAmount) = debtors.first,
                  var (creditorName, creditorAmount) = creditors.first else {
                break
            }
            (debtorName, debtorAmount) = debtors.min { $0.value < $1.value }!
            (creditorName, creditorAmount) = creditors.max { $0.value < $1.value }!
            let amountToSettle = min(-debtorAmount, creditorAmount)
            
            print("🔵 Створюємо транзакцію: \(debtorName) -> \(creditorName): \(amountToSettle)")
            
            let messageKey = "\(debtorName)_\(creditorName)"
            
            // ✅ ВИПРАВЛЕНО: Простий формат без локалізації
            let formattedAmount = String(format: "%.2f", amountToSettle)
            let currencySymbol = trip.baseCurrency == "UAH" ? "грн" : trip.baseCurrency
            let localizedMessage = Text("\(debtorName) -> \(creditorName): \(formattedAmount) \(currencySymbol)")
            
            transactions.append(BalanceInfo(
                messageKey: messageKey,
                localizedMessage: localizedMessage,
                isSettled: false,
                debtor: debtorName,
                creditor: creditorName,
                amount: amountToSettle
            ))
            
            debtors[debtorName]? += amountToSettle
            creditors[creditorName]? -= amountToSettle
            
            if abs(debtors[debtorName] ?? 0) < 0.01 { debtors.removeValue(forKey: debtorName) }
            if abs(creditors[creditorName] ?? 0) < 0.01 { creditors.removeValue(forKey: creditorName) }
        }
        
        for (name, balance) in originalBalances {
            if abs(balance) < 0.01 {
                let localizedMessage = Text(String(format: NSLocalizedString("person_owes_nothing", comment: ""), name))
                transactions.append(BalanceInfo(
                    messageKey: name,
                    localizedMessage: localizedMessage,
                    isSettled: true,
                    debtor: "",
                    creditor: "",
                    amount: 0
                ))
            }
        }
        
        print("🔵 Всього транзакцій: \(transactions.count)")
        print("🔵 === КІНЕЦЬ РОЗРАХУНКУ ===")
        
        return transactions
    }
}
