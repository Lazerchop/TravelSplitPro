import SwiftUI

struct LaunchView: View {
    // Ця змінна контролює, чи показувати цей екран
    @Binding var isShowingLaunchView: Bool
    
    // Змінні для анімації
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5

    var body: some View {
        ZStack {
            // Фон (можете обрати будь-який колір)
            Color(.systemBackground)
                .ignoresSafeArea()
            
            // Ваше лого
            Image("AppLogo") // Ім'я, яке ви вказали в Assets!
                .resizable()
                .scaledToFit()
                .frame(width: 200) // Налаштуйте розмір
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onAppear {
            // Анімація появи
            withAnimation(.easeInOut(duration: 1.5)) {
                self.scale = 1.0
                self.opacity = 1.0
            }
            
            // Чекаємо 2.5 секунди...
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                // ... і плавно ховаємо цей екран
                withAnimation {
                    self.isShowingLaunchView = false
                }
            }
        }
    }
}
