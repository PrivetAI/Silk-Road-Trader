import SwiftUI

struct CaravanView: View {
    @EnvironmentObject var store: CaravanStore
    @State private var selectedTown: Int?
    @State private var section = 0   // 0 map, 1 cargo, 2 upgrades

    // Single sheet item that can represent either the town-selection or the travel-outcome
    // sheet. iOS 15 only honours the LAST .sheet modifier on a view; using one enum item
    // with a single .sheet avoids the silent suppression of the first sheet.
    private enum CaravanSheet: Identifiable {
        case pickTown(Int)
        case outcome(CaravanTravelOutcome)
        var id: Int {
            switch self {
            case .pickTown(let tid): return tid
            case .outcome(let o): return -1_000_000 - o.id
            }
        }
    }

    private var activeSheet: CaravanSheet? {
        // Outcome takes priority: it is set after travel clears selectedTown.
        if let o = store.pendingTravelOutcome { return .outcome(o) }
        if let t = selectedTown { return .pickTown(t) }
        return nil
    }

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 0) {
                sectionPicker
                ScrollView {
                    VStack(spacing: 14) {
                        switch section {
                        case 0: mapSection
                        case 1: cargoSection
                        default: upgradesSection
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Caravan")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
        .sheet(item: Binding(
            get: { activeSheet },
            set: { newVal in
                if newVal == nil {
                    selectedTown = nil
                    store.pendingTravelOutcome = nil
                }
            }
        )) { sheet in
            switch sheet {
            case .pickTown(let tid):
                TravelSheet(townId: tid) { selectedTown = nil }
                    .environmentObject(store)
            case .outcome(let outcome):
                TravelOutcomeSheet(outcome: outcome) { store.pendingTravelOutcome = nil }
            }
        }
    }

    private var sectionPicker: some View {
        HStack(spacing: 0) {
            picker(0, "Map")
            picker(1, "Cargo")
            picker(2, "Upgrades")
        }
        .padding(4)
        .background(CaravanPalette.panel)
        .overlay(Rectangle().fill(CaravanPalette.panelRaised).frame(height: 1), alignment: .bottom)
    }

    private func picker(_ i: Int, _ label: String) -> some View {
        Button { section = i } label: {
            Text(label)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(section == i ? .white : CaravanPalette.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(section == i ? CaravanPalette.terracotta : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: Map section

    private var mapSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("At: \(store.currentTown.name)")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text("Tap a connected town to travel")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                }
                Spacer()
                Text("Day \(store.save.day)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.teal)
            }

            CaravanMapView { town in
                if town != store.save.currentTownId,
                   CaravanRoutes.route(from: store.save.currentTownId, to: town) != nil {
                    selectedTown = town
                } else if town == store.save.currentTownId {
                    // tapping current town: no-op
                }
            }
            .frame(height: 360)
            .caravanPanel()

            // Reachable destinations list.
            VStack(alignment: .leading, spacing: 8) {
                Text("Routes from here")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
                ForEach(CaravanRoutes.neighbors(of: store.save.currentTownId), id: \.1) { neighbor in
                    routeRow(dest: neighbor.0, routeId: neighbor.1)
                }
            }
            .padding(14)
            .caravanPanel()
        }
    }

    private func routeRow(dest: Int, routeId: Int) -> some View {
        let town = CaravanTowns.byId(dest)
        let route = CaravanRoutes.all.first { $0.id == routeId }
        let days = route.map { store.legDays(route: $0) } ?? 0
        return Button { selectedTown = dest } label: {
            HStack(spacing: 10) {
                CaravanTownNode(isCurrent: false, isReachable: true,
                                hasWarehouse: store.townState(dest).hasWarehouse, size: 22)
                VStack(alignment: .leading, spacing: 1) {
                    Text(town.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text(town.region)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                }
                Spacer()
                Text("\(days)d")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.teal)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: Cargo section

    private var cargoSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Cargo Manifest")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Spacer()
                Text("\(store.cargoUsed)/\(store.capacity) slots")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
            }

            if store.save.inventory.isEmpty {
                emptyCard("Your caravan is empty. Buy goods in the Market to start trading.")
            } else {
                ForEach(store.save.inventory) { cargo in
                    cargoRow(cargo)
                }
            }

            // Warehouse for current town.
            warehouseCard
        }
    }

    private func cargoRow(_ cargo: CaravanCargo) -> some View {
        let commodity = CaravanCommodities.byId(cargo.commodityId)
        let sell = store.sellPrice(commodity: cargo.commodityId, town: store.save.currentTownId)
        let profit = (sell - cargo.avgCost) * cargo.qty
        return HStack(spacing: 10) {
            CaravanCommodityGlyph(commodity: commodity, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(commodity.name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Text("Qty \(cargo.qty) • avg cost \(cargo.avgCost)g")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text("Sells \(sell)g")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Text((profit >= 0 ? "+" : "") + CaravanFmt.grouped(profit) + "g")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(profit >= 0 ? CaravanPalette.up : CaravanPalette.down)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .caravanPanel()
    }

    private var warehouseCard: some View {
        let tid = store.save.currentTownId
        let ts = store.townState(tid)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Warehouse — \(store.currentTown.name)")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Spacer()
            }
            if !ts.hasWarehouse {
                Text("Build a warehouse here to stockpile goods between visits.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
                Button {
                    store.buyWarehouse(town: tid)
                } label: {
                    Text("Build Warehouse — \(CaravanFmt.gold(store.warehouseCost))")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(store.save.gold >= store.warehouseCost ? CaravanPalette.gold : CaravanPalette.lock))
                }
                .buttonStyle(.plain)
                .disabled(store.save.gold < store.warehouseCost)
            } else {
                if ts.warehouse.isEmpty {
                    Text("Empty. Store cargo here, then sell or carry it later.")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                } else {
                    ForEach(ts.warehouse) { cargo in
                        warehouseRow(cargo)
                    }
                }
                // Store-from-cargo controls.
                if !store.save.inventory.isEmpty {
                    Text("Store from caravan")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textMuted)
                    ForEach(store.save.inventory) { cargo in
                        storeRow(cargo)
                    }
                }
            }
        }
        .padding(14)
        .caravanPanel()
    }

    private func warehouseRow(_ cargo: CaravanCargo) -> some View {
        let commodity = CaravanCommodities.byId(cargo.commodityId)
        return HStack(spacing: 8) {
            CaravanCommodityGlyph(commodity: commodity, size: 28)
            Text("\(commodity.name) × \(cargo.qty)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            Spacer()
            Button {
                store.withdrawCargo(commodity: cargo.commodityId, qty: cargo.qty)
            } label: {
                Text("Load")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(CaravanPalette.teal))
            }
            .buttonStyle(.plain)
            .disabled(store.cargoFree == 0)
        }
    }

    private func storeRow(_ cargo: CaravanCargo) -> some View {
        let commodity = CaravanCommodities.byId(cargo.commodityId)
        return HStack(spacing: 8) {
            CaravanCommodityGlyph(commodity: commodity, size: 28)
            Text("\(commodity.name) × \(cargo.qty)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            Spacer()
            Button {
                store.storeCargo(commodity: cargo.commodityId, qty: cargo.qty)
            } label: {
                Text("Store")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(CaravanPalette.gold))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Upgrades section

    private var upgradesSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Caravan Upgrades")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Spacer()
                HStack(spacing: 4) {
                    CaravanCoinShape(size: 16)
                    Text(CaravanFmt.grouped(store.save.gold))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                }
            }
            upgradeCard(kind: 0, title: "Cargo Capacity",
                        detail: "Each level adds 6 cargo slots.",
                        level: store.save.upgrades.capacityLevel,
                        valueText: "\(store.capacity) slots",
                        maxed: store.capacityMaxed())
            upgradeCard(kind: 1, title: "Caravan Speed",
                        detail: "Each level cuts 1 day from every leg.",
                        level: store.save.upgrades.speedLevel,
                        valueText: "-\(store.save.upgrades.speedLevel)d per leg",
                        maxed: store.speedMaxed())
            upgradeCard(kind: 2, title: "Guard Strength",
                        detail: "Better odds of fending off bandit raids.",
                        level: store.save.upgrades.guardLevel,
                        valueText: "Level \(store.save.upgrades.guardLevel)",
                        maxed: store.guardMaxed())
        }
    }

    private func upgradeCard(kind: Int, title: String, detail: String, level: Int, valueText: String, maxed: Bool) -> some View {
        let cost = store.upgradeCost(kind, level: level)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text(detail)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                }
                Spacer()
                Text(valueText)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.teal)
            }
            if maxed {
                Text("Fully upgraded")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.gold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(CaravanPalette.panelDeep))
            } else {
                Button {
                    store.buyUpgrade(kind)
                } label: {
                    Text("Upgrade — \(CaravanFmt.gold(cost))")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(store.save.gold >= cost ? CaravanPalette.terracotta : CaravanPalette.lock))
                }
                .buttonStyle(.plain)
                .disabled(store.save.gold < cost)
            }
        }
        .padding(14)
        .caravanPanel()
    }

    private func emptyCard(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundColor(CaravanPalette.textSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 26)
            .padding(.horizontal, 18)
            .caravanPanel()
    }
}

// MARK: - Travel confirmation sheet

struct TravelSheet: View {
    @EnvironmentObject var store: CaravanStore
    let townId: Int
    var onClose: () -> Void

    var body: some View {
        let town = CaravanTowns.byId(townId)
        let route = CaravanRoutes.route(from: store.save.currentTownId, to: townId)
        let days = route.map { store.legDays(route: $0) } ?? 0

        ZStack {
            CaravanBackground()
            VStack(spacing: 18) {
                Capsule().fill(CaravanPalette.panelRaised).frame(width: 40, height: 5).padding(.top, 10)
                VStack(spacing: 6) {
                    CaravanTownNode(isCurrent: false, isReachable: true,
                                    hasWarehouse: store.townState(townId).hasWarehouse, size: 56)
                    Text("Travel to \(town.name)")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text(town.region + " • " + town.specialty)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 22)

                VStack(spacing: 10) {
                    detailLine("Journey length", "\(days) day\(days == 1 ? "" : "s")")
                    detailLine("Arrives on", "Day \(store.save.day + days)")
                    detailLine("Reputation here", "\(store.townState(townId).reputation)/100")
                }
                .padding(.horizontal, 22)

                Text("The road may bring bandits, sandstorms, oases or merchant tips. Upgrade guards to travel safer.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                Button {
                    store.travel(to: townId)
                    onClose()
                } label: {
                    Text("Set Out")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(CaravanPalette.terracotta))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                Spacer(minLength: 8)
            }
        }
    }

    private func detailLine(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(CaravanPalette.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
        }
    }
}

// MARK: - Travel outcome sheet

struct TravelOutcomeSheet: View {
    let outcome: CaravanTravelOutcome
    var onClose: () -> Void

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 18) {
                Capsule().fill(CaravanPalette.panelRaised).frame(width: 40, height: 5).padding(.top, 10)
                Spacer()
                accent
                    .frame(width: 96, height: 96)
                Text(outcome.title)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                Text(outcome.detail)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                if outcome.goldDelta != 0 {
                    Text((outcome.goldDelta > 0 ? "+" : "") + CaravanFmt.gold(outcome.goldDelta))
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(outcome.goldDelta > 0 ? CaravanPalette.up : CaravanPalette.down)
                }
                if outcome.extraDays > 0 {
                    Text("+\(outcome.extraDays) day on the road")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.warn)
                }
                Spacer()
                Button {
                    onClose()
                } label: {
                    Text("Continue")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(CaravanPalette.teal))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                Spacer(minLength: 8)
            }
        }
    }

    @ViewBuilder
    private var accent: some View {
        switch outcome.kind {
        case .bandits:
            ZStack {
                Circle().fill(CaravanPalette.danger.opacity(0.18))
                CaravanDiamond().fill(CaravanPalette.danger).frame(width: 44, height: 44)
            }
        case .sandstorm:
            ZStack {
                Circle().fill(CaravanPalette.warn.opacity(0.18))
                CaravanDuneShape().fill(CaravanPalette.warn).frame(width: 52, height: 36)
            }
        case .oasis:
            ZStack {
                Circle().fill(CaravanPalette.up.opacity(0.18))
                CaravanCoinShape(size: 48)
            }
        case .tip:
            ZStack {
                Circle().fill(CaravanPalette.teal.opacity(0.18))
                CaravanHexagon().fill(CaravanPalette.teal).frame(width: 44, height: 44)
            }
        case .safe:
            ZStack {
                Circle().fill(CaravanPalette.teal.opacity(0.18))
                CaravanCompassShape().fill(CaravanPalette.teal).frame(width: 50, height: 50)
            }
        }
    }
}
