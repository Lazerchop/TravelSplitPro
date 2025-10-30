import SwiftUI
import SwiftData

@main
struct TravelSplitProApp: App {
    
    // ---- ★★★ ВИПРАВЛЕННЯ 1: Оновлюємо значення за замовчуванням
    @AppStorage("colorScheme") private var activeColorScheme: String = "light"
    @AppStorage("language") private var languageCode: String = "uk"
    
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    @State private var isShowingLaunchView = true
    
    // ---- ★★★ ВИПРАВЛЕННЯ 2: Прибираємо логіку "system" ----
    var currentLocale: Locale {
        // Ми завжди примусово встановлюємо мову
        return Locale(identifier: languageCode)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if hasCompletedOnboarding {
                    TripListView()
                } else {
                    OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                }
                
                if isShowingLaunchView {
                    LaunchView(isShowingLaunchView: $isShowingLaunchView)
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(getScheme())
            .environment(\.locale, currentLocale)
        }
        .modelContainer(for: [Trip.self, Expense.self])
    }
    
    // ---- ★★★ ВИПРАVЛЕННЯ 3: Прибираємо логіку "system" (default) ----
    func getScheme() -> ColorScheme { // Повертає НЕ опціонал
        if activeColorScheme == "dark" {
            return .dark
        }
        // За замовчуванням завжди світла
        return .light
    }
}
