import SwiftUI

struct SettingsView: View {
    // ---- ★★★ ВИПРАВЛЕННЯ 1: Встановлюємо "light" (Світла) як тему за замовчуванням
    @AppStorage("colorScheme") private var activeColorScheme: String = "light"
    // ---- ★★★ ВИПРАВЛЕННЯ 2: Повертаємо Picker мови
    @AppStorage("language") private var languageCode: String = "uk"
    
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("view")) {
                    Picker("app_theme", selection: $activeColorScheme) {
                        // ---- ★★★ ВИПРАВЛЕННЯ 3: Прибрали "system" ----
                        Text("light").tag("light")
                        Text("dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }
                
                // ---- ★★★ ВИПРАВЛЕННЯ 4: Повернули секцію вибору мови ★★★ ----
                Section(header: Text("language")) {
                    Picker("language", selection: $languageCode) {
                        // ---- ★★★ ВИПРАВЛЕННЯ 5: Прибрали "system" ----
                        Text("English").tag("en")
                        Text("Українська").tag("uk")
                    }
                    .pickerStyle(.segmented)
                }
                
                Section {
                    Button(action: { dismiss() }) {
                        Text("done")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle(Text("settings"))
        }
    }
}

#Preview {
    SettingsView()
}
