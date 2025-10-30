import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    
    // Встановлюємо "uk" (Українська) як мову за замовчуванням
    @AppStorage("language") private var languageCode: String = "uk"
    @AppStorage("userName") private var userName: String = ""
    
    @State private var currentTab = 0

    var body: some View {
        TabView(selection: $currentTab) {
            
            // --- СТОРІНКА 1: ВІТАННЯ ---
            OnboardingPage(
                imageName: "AppLogo",
                isImageSystem: false,
                titleKey: "onboarding_welcome_title",
                subtitleKey: "onboarding_welcome_subtitle",
                tab: 0,
                currentTab: $currentTab
            )
            .tag(0)
            
            // --- СТОРІНКА 2: ПОЯСНЕННЯ ---
            OnboardingPage(
                imageName: "person.3.fill",
                isImageSystem: true,
                titleKey: "onboarding_explain_title",
                subtitleKey: "onboarding_explain_subtitle",
                tab: 1,
                currentTab: $currentTab
            )
            .tag(1)
            
            // --- СТОРІНКА 3: МОВА ---
            OnboardingPage(
                imageName: "globe",
                isImageSystem: true,
                titleKey: "onboarding_language_title",
                subtitleKey: "onboarding_language_subtitle",
                tab: 2,
                currentTab: $currentTab,
                content: {
                    AnyView(
                        Picker("language", selection: $languageCode) {
                            // Прибрали "system"
                            Text("English").tag("en")
                            Text("Українська").tag("uk")
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                    )
                }
            )
            .tag(2)
            
            // --- СТОРІНКА 4: "РЕЄСТРАЦІЯ" (Ім'я) ---
            OnboardingPage(
                imageName: "person.text.rectangle.fill",
                isImageSystem: true,
                titleKey: "onboarding_name_title",
                subtitleKey: "onboarding_name_subtitle",
                tab: 3,
                currentTab: $currentTab,
                isFinalPage: true,
                onDone: {
                    withAnimation {
                        hasCompletedOnboarding = true
                    }
                },
                content: {
                    AnyView(
                        TextField("onboarding_name_placeholder", text: $userName)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)
                    )
                }
            )
            .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea()
    }
}

// --- ★★★ ОCЬ ЧОГО НЕ ВИСТАЧАЛО ★★★ ---
// --- ДОПОМІЖНА СТРУКТКТУРА для сторінки ---

struct OnboardingPage: View {
    let imageName: String
    let isImageSystem: Bool
    let titleKey: LocalizedStringKey
    let subtitleKey: LocalizedStringKey
    let tab: Int
    
    @Binding var currentTab: Int
    
    var isFinalPage: Bool = false
    var onDone: (() -> Void)?
    
    var content: (() -> AnyView)?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Group {
                if isImageSystem {
                    Image(systemName: imageName)
                        .resizable()
                } else {
                    Image(imageName)
                        .resizable()
                }
            }
            .scaledToFit()
            .frame(width: 150, height: 150)
            .padding()
            
            Text(titleKey)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            
            Text(subtitleKey)
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            if let content = content {
                content()
                    .padding(.top)
            }
            
            Spacer()
            
            Button(action: {
                if isFinalPage {
                    if !userName.isEmpty {
                        onDone?()
                    }
                } else {
                    withAnimation {
                        currentTab += 1
                    }
                }
            }) {
                Text(isFinalPage ? "onboarding_start_button" : "next")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .disabled(isFinalPage && userName.isEmpty)
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            
        }
        .padding(30)
    }
    
    @AppStorage("userName") private var userName: String = ""
}

// --- І ЦЕ ТЕЖ БУЛО ПОТРІБНО ---
#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
