import SwiftUI
import SwiftData

struct CreateTripView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    @AppStorage("userName") private var userName: String = ""
    
    // ---- ★★★ ЗМІННА НАЗИВАЄТЬСЯ `currentStep` ★★★ ----
    @State private var currentStep = 1
    
    @State private var tripName: String = ""
    @State private var selectedIcon: String = "airplane"
    let icons = ["airplane", "car.fill", "figure.hiking", "bag.fill", "briefcase.fill", "house.fill"]
    @FocusState private var focusedField: Int?
    
    @State private var participantNames: [String]
    
    // --- НОВІ ПОЛЯ ДЛЯ ВАЛЮТИ ---
    private let currencies = Currency.samples // <-- НОВЕ (Припускаємо, що Currency.swift існує)
    @State private var selectedCurrencyCode: String = Currency.samples.first?.code ?? "USD" // <-- НОВЕ
    
    init() {
        let savedName = UserDefaults.standard.string(forKey: "userName") ?? ""
        _participantNames = State(initialValue: [savedName, ""])
    }
    
    
    var body: some View {
        NavigationStack {
            
            // ---- ★★★ ВИПРАВЛЕННЯ ТУТ: (було $currentTab) ★★★ ----
            TabView(selection: $currentStep) {
                step1.tag(1)
                step2.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.default, value: currentStep)
            
            HStack {
                if currentStep == 2 {
                    Button("add_participant") {
                        participantNames.append("")
                        focusedField = participantNames.count - 1
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                Button(action: {
                    if currentStep == 1 {
                        withAnimation { currentStep = 2 }
                    } else {
                        saveTrip()
                    }
                }) {
                    Text(currentStep == 1 ? "next" : "save")
                }
                .buttonStyle(.borderedProminent)
                .disabled(currentStep == 1 && tripName.isEmpty)
            }
            .padding()
            
            .navigationTitle(currentStep == 1 ? Text("new_trip") : Text("who_is_going"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
            }
        }
    }
    
    var step1: some View {
        Form {
            Section(header: Text("trip_info")) {
                TextField("trip_name_placeholder", text: $tripName)
            }
            
            // --- НОВА СЕКЦІЯ ДЛЯ ВИБОРУ ВАЛЮТИ ---
            Section(header: Text("base_currency")) { // <-- НОВЕ
                Picker("base_currency", selection: $selectedCurrencyCode) { // <-- НОВЕ
                    ForEach(currencies, id: \.code) { currency in // <-- НОВЕ
                        Text("\(currency.symbol) \(currency.code)").tag(currency.code) // <-- НОВЕ
                    }
                }
                .pickerStyle(.automatic) // <-- НОВЕ
            }
            
            Section(header: Text("theme_icon")) {
                Picker("theme_icon", selection: $selectedIcon) {
                    ForEach(icons, id: \.self) { icon in
                        Image(systemName: icon).tag(icon)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }
    
    var step2: some View {
        Form {
            Section(header: Text("participants"), footer: Text("participants_footer")) {
                
                ForEach($participantNames.indices, id: \.self) { index in
                    TextField("",
                              text: $participantNames[index],
                              prompt: Text(String(format: NSLocalizedString("participant_name_placeholder", comment: ""), index + 1)))
                    .focused($focusedField, equals: index)
                }
                .onDelete(perform: removeParticipant)
            }
        }
    }
    
    func removeParticipant(at offsets: IndexSet) {
        participantNames.remove(atOffsets: offsets)
    }
    
    func saveTrip() {
        print("🟢🟢🟢 saveTrip() ВИКЛИКАНА!")
        print("📝 tripName: '\(tripName)'")
        print("👥 participantNames: \(participantNames)")
        print("🎨 selectedIcon: '\(selectedIcon)'")
        print("💰 selectedCurrencyCode: '\(selectedCurrencyCode)'")
        
        let finalParticipants = participantNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        print("👥 finalParticipants: \(finalParticipants)")
        
        guard !finalParticipants.isEmpty else {
            print("❌ Немає учасників!")
            return
        }
        
        let newTrip = Trip(
            name: tripName,
            themeIcon: selectedIcon,
            participants: finalParticipants,
            baseCurrency: selectedCurrencyCode,
            isCompleted: false,
            creationDate: Date()
        )
        
        print("✅ Trip створено")
        modelContext.insert(newTrip)
        print("✅ Trip вставлено в контекст")
        
        do {
            try modelContext.save()
            print("✅✅✅ ЗБЕРЕЖЕНО!")
            dismiss()
            print("✅ dismiss() викликано")
        } catch {
            print("❌ ПОМИЛКА: \(error)")
        }
    }
}
