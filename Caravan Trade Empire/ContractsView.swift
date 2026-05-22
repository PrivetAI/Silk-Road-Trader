import SwiftUI

struct ContractsView: View {
    @EnvironmentObject var store: CaravanStore

    var body: some View {
        ZStack {
            CaravanBackground()
            ScrollView {
                VStack(spacing: 16) {
                    activeSection
                    availableSection
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Contracts")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
    }

    private var activeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("Active", count: store.activeContracts.count, sub: "max 3")
            if store.activeContracts.isEmpty {
                emptyCard("No active contracts. Accept a delivery below to earn gold and reputation.")
            } else {
                ForEach(store.activeContracts) { contract in
                    contractCard(contract, active: true)
                }
            }
        }
    }

    private var availableSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("Available", count: store.availableContracts.count, sub: nil)
            if store.availableContracts.isEmpty {
                emptyCard("New contracts are posted every few days. Travel to advance time.")
            } else {
                ForEach(store.availableContracts) { contract in
                    contractCard(contract, active: false)
                }
            }
        }
    }

    private func sectionHeader(_ title: String, count: Int, sub: String?) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            Text("\(count)")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 8).padding(.vertical, 2)
                .background(Capsule().fill(CaravanPalette.teal))
            if let sub = sub {
                Text(sub)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
            }
            Spacer()
        }
    }

    private func contractCard(_ contract: CaravanContract, active: Bool) -> some View {
        let commodity = CaravanCommodities.byId(contract.commodityId)
        let dest = CaravanTowns.byId(contract.destTownId)
        let status = store.contractStatus(contract)

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                CaravanCommodityGlyph(commodity: commodity, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Deliver \(contract.qty) \(commodity.name)")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text("to \(dest.name) • \(dest.region)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                }
                Spacer()
            }

            HStack(spacing: 16) {
                rewardChip(CaravanCoinShape(size: 16), "\(CaravanFmt.grouped(contract.rewardGold))g")
                rewardChip(CaravanMedalShape(color: CaravanPalette.teal, size: 18), "+\(contract.rewardRep) rep")
                Spacer()
                if active {
                    Text(status.text)
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(status.color)
                } else {
                    Text("Due in \(max(0, contract.dueDay - store.save.day))d")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                }
            }

            if active {
                if store.canFulfill(contract) {
                    Button {
                        store.fulfillContract(contract.uid)
                    } label: {
                        actionLabel("Deliver Now", CaravanPalette.success)
                    }
                    .buttonStyle(.plain)
                } else {
                    Text(fulfillHint(contract))
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 10).fill(CaravanPalette.panelDeep))
                }
            } else {
                Button {
                    store.acceptContract(contract.uid)
                } label: {
                    actionLabel(store.activeContracts.count >= 3 ? "Active slots full (3)" : "Accept Contract",
                                store.activeContracts.count >= 3 ? CaravanPalette.lock : CaravanPalette.terracotta)
                }
                .buttonStyle(.plain)
                .disabled(store.activeContracts.count >= 3)
            }
        }
        .padding(14)
        .caravanPanel()
    }

    private func rewardChip<V: View>(_ icon: V, _ text: String) -> some View {
        HStack(spacing: 5) {
            icon
            Text(text)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
        }
    }

    private func fulfillHint(_ contract: CaravanContract) -> String {
        let dest = CaravanTowns.byId(contract.destTownId)
        let commodity = CaravanCommodities.byId(contract.commodityId)
        let haveQty = store.cargoQty(contract.commodityId)
        if contract.destTownId != store.save.currentTownId {
            return "Travel to \(dest.name) to deliver"
        } else if haveQty < contract.qty {
            return "Need \(contract.qty - haveQty) more \(commodity.name) in cargo"
        } else {
            return "Deadline passed"
        }
    }

    private func actionLabel(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color))
    }

    private func emptyCard(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundColor(CaravanPalette.textSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .padding(.horizontal, 18)
            .caravanPanel()
    }
}
