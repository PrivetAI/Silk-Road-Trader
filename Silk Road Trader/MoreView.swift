import SwiftUI

struct MoreView: View {
    @EnvironmentObject var store: CaravanStore
    @State private var showPrivacy = false
    @State private var showHowTo = false
    @State private var showResetConfirm = false

    private let privacyURL = "https://silkroadtrader.org/click.php"

    var body: some View {
        ZStack {
            CaravanBackground()
            ScrollView {
                VStack(spacing: 16) {
                    settingsCard
                    infoCard
                    dangerCard
                    aboutCard
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("More")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
        .sheet(isPresented: $showPrivacy) {
            SilkRoadWebPanel(silkRoadURLString: privacyURL)
                .edgesIgnoringSafeArea(.all)
        }
        .sheet(isPresented: $showHowTo) {
            HowToPlaySheet { showHowTo = false }
        }
        .alert(isPresented: $showResetConfirm) {
            Alert(
                title: Text("Reset Progress"),
                message: Text("This permanently erases your caravan, gold, contracts and achievements. A brand-new world begins."),
                primaryButton: .destructive(Text("Reset")) {
                    store.resetProgress()
                },
                secondaryButton: .cancel()
            )
        }
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Settings")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            toggleRow("Sound", isOn: Binding(
                get: { store.settings.soundOn },
                set: { store.settings.soundOn = $0; store.saveSettings() }))
            Divider().background(CaravanPalette.panelRaised)
            toggleRow("Haptics", isOn: Binding(
                get: { store.settings.hapticsOn },
                set: { store.settings.hapticsOn = $0; store.saveSettings() }))
        }
        .padding(16)
        .caravanPanel()
    }

    private func toggleRow(_ label: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: CaravanPalette.teal))
        }
    }

    private var infoCard: some View {
        VStack(spacing: 0) {
            navRow("How to Play") { showHowTo = true }
            Divider().background(CaravanPalette.panelRaised)
            navRow("Privacy Policy") { showPrivacy = true }
        }
        .padding(.vertical, 4)
        .caravanPanel()
    }

    private func navRow(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Spacer()
                CaravanArrowUp()
                    .fill(CaravanPalette.textMuted)
                    .frame(width: 12, height: 12)
                    .rotationEffect(.degrees(90))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var dangerCard: some View {
        Button {
            showResetConfirm = true
        } label: {
            Text("Reset Progress")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.danger)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .caravanPanel()
        }
        .buttonStyle(.plain)
    }

    private var aboutCard: some View {
        VStack(spacing: 6) {
            CaravanCamelMark()
                .frame(width: 54, height: 54)
            Text("Silk Road Trader")
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            Text("Version 1.0")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(CaravanPalette.textMuted)
            Text("Buy low along the silk road, sell high across the sands, and build a trading empire.")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(CaravanPalette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .caravanPanel()
    }
}

// MARK: - How to play sheet

struct HowToPlaySheet: View {
    var onClose: () -> Void

    private let steps: [(String, String)] = [
        ("Buy low", "At each town's Market, prices differ by goods. Watch the trend arrows and buy what's cheap."),
        ("Travel", "On the Caravan tab, tap a connected town on the map. Each leg costs days — and may bring events."),
        ("Sell high", "Carry goods to a town where they fetch more. Profit grows your gold and net worth."),
        ("Contracts", "Accept timed deliveries for big gold and reputation rewards. Mind the deadline."),
        ("Upgrade", "Spend gold on capacity, speed, guards and warehouses to trade bigger and safer."),
        ("Rise in rank", "Grow your net worth from Peddler all the way to a Caravan Empire.")
    ]

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 0) {
                Capsule().fill(CaravanPalette.panelRaised).frame(width: 40, height: 5).padding(.top, 10)
                Text("How to Play")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                    .padding(.top, 10)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(0..<steps.count, id: \.self) { i in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(i + 1)")
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Circle().fill(CaravanPalette.terracotta))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(steps[i].0)
                                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                                        .foregroundColor(CaravanPalette.textPrimary)
                                    Text(steps[i].1)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(CaravanPalette.textSecondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(14)
                            .caravanPanel()
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 20)
                }
                Button(action: onClose) {
                    Text("Got it")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(CaravanPalette.teal))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 18)
                .padding(.bottom, 18)
            }
        }
    }
}
