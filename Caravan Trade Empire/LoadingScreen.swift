import SwiftUI

// Splash shown while the launch check runs.
struct CaravanLoadingScreen: View {
    @State private var spin = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 28) {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(CaravanPalette.panel)
                        .frame(width: 132, height: 132)
                    CaravanCompassShape()
                        .fill(style: FillStyle(eoFill: true))
                        .foregroundColor(CaravanPalette.teal.opacity(0.35))
                        .frame(width: 110, height: 110)
                        .rotationEffect(.degrees(spin ? 360 : 0))
                    CaravanCamelMark()
                        .frame(width: 64, height: 64)
                        .scaleEffect(pulse ? 1.06 : 0.94)
                }
                Text("CARAVAN TRADE EMPIRE")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(CaravanPalette.textPrimary)
                Text("Loading the silk road…")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) { spin = true }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}
