import SwiftUI

struct FeltBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.13, green: 0.33, blue: 0.24),
                    Color(red: 0.07, green: 0.20, blue: 0.15),
                    Color(red: 0.04, green: 0.12, blue: 0.09),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [.clear, .black.opacity(0.32)],
                center: .center,
                startRadius: 40,
                endRadius: 520
            )
        }
        .ignoresSafeArea()
    }
}
