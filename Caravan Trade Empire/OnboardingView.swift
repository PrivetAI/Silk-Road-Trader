import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: CaravanStore
    @Binding var isPresented: Bool
    @State private var page = 0

    private let pages: [(String, String)] = [
        ("Welcome, Merchant", "The silk road stretches across sand, sea and mountain. Build a trading empire one caravan at a time."),
        ("Buy Low, Sell High", "Each town prices goods differently. Buy where they're cheap, haul them across the map, and sell where they're dear."),
        ("Brave the Road", "Travel costs days and may bring bandits, sandstorms or lucky oases. Upgrade your caravan to go further and safer.")
    ]

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 24) {
                Spacer()
                art(page)
                    .frame(width: 130, height: 130)
                VStack(spacing: 10) {
                    Text(pages[page].0)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                        .multilineTextAlignment(.center)
                    Text(pages[page].1)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? CaravanPalette.terracotta : CaravanPalette.panelRaised)
                            .frame(width: i == page ? 22 : 8, height: 8)
                    }
                }
                Button {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        store.markOnboardingDone()
                        withAnimation { isPresented = false }
                    }
                } label: {
                    Text(page < pages.count - 1 ? "Next" : "Start Trading")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(CaravanPalette.terracotta))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)

                Button {
                    store.markOnboardingDone()
                    withAnimation { isPresented = false }
                } label: {
                    Text("Skip")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textMuted)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 26)
            }
        }
    }

    @ViewBuilder
    private func art(_ i: Int) -> some View {
        switch i {
        case 0:
            ZStack {
                Circle().fill(CaravanPalette.gold.opacity(0.18))
                CaravanCamelMark()
                    .frame(width: 96, height: 96)
            }
        case 1:
            ZStack {
                Circle().fill(CaravanPalette.teal.opacity(0.18))
                CaravanTabMarketIcon(color: CaravanPalette.terracotta, size: 86)
            }
        default:
            ZStack {
                Circle().fill(CaravanPalette.terracotta.opacity(0.16))
                CaravanCompassShape()
                    .fill(CaravanPalette.teal)
                    .frame(width: 88, height: 88)
            }
        }
    }
}
