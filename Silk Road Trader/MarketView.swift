import SwiftUI

struct MarketView: View {
    @EnvironmentObject var store: CaravanStore
    @State private var tradeCommodity: Int?
    @State private var isBuying = true

    var body: some View {
        ZStack {
            CaravanBackground()
            VStack(spacing: 0) {
                statusBar
                marketHeader
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(CaravanCommodities.all) { commodity in
                            MarketRow(commodity: commodity,
                                      onTap: { buying in
                                          isBuying = buying
                                          tradeCommodity = commodity.id
                                      })
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 6)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Market")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
        .sheet(item: Binding(get: {
            tradeCommodity.map { TradeTarget(id: $0) }
        }, set: { newVal in
            tradeCommodity = newVal?.id
        })) { target in
            TradeSheet(commodityId: target.id, isBuying: isBuying)
                .environmentObject(store)
        }
    }

    private struct TradeTarget: Identifiable { let id: Int }

    private var statusBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 5) {
                CaravanCoinShape(size: 18)
                Text(CaravanFmt.grouped(store.save.gold))
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("Net Worth")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
                Text(CaravanFmt.grouped(store.netWorth) + "g")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.teal)
            }
            VStack(alignment: .trailing, spacing: 0) {
                Text("Day")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
                Text("\(store.save.day)")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(CaravanPalette.panel)
        .overlay(Rectangle().fill(CaravanPalette.panelRaised).frame(height: 1), alignment: .bottom)
    }

    private var marketHeader: some View {
        VStack(spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.currentTown.name)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text(store.currentTown.region + " • " + store.currentTown.specialty)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text("Cargo \(store.cargoUsed)/\(store.capacity)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                    HStack(spacing: 4) {
                        Text("Rep")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(CaravanPalette.textMuted)
                        CaravanRepBar(value: store.townState(store.save.currentTownId).reputation)
                            .frame(width: 64)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)

            // Latest market news headline (if any).
            if let news = store.save.news.first {
                HStack(spacing: 8) {
                    Circle()
                        .fill(newsColor(news.kind))
                        .frame(width: 7, height: 7)
                    Text(news.text)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(CaravanPalette.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(CaravanPalette.panelDeep)
                )
                .padding(.horizontal, 14)
            }
        }
        .padding(.bottom, 2)
    }

    private func newsColor(_ kind: Int) -> Color {
        switch kind {
        case 1: return CaravanPalette.up
        case 2: return CaravanPalette.down
        default: return CaravanPalette.textMuted
        }
    }
}

// MARK: - Market row

struct MarketRow: View {
    @EnvironmentObject var store: CaravanStore
    let commodity: CaravanCommodity
    var onTap: (Bool) -> Void

    var body: some View {
        let buy = store.buyPrice(commodity: commodity.id, town: store.save.currentTownId)
        let sell = store.sellPrice(commodity: commodity.id, town: store.save.currentTownId)
        let trend = store.trend(commodity: commodity.id, town: store.save.currentTownId)
        let owned = store.cargoQty(commodity.id)

        HStack(spacing: 10) {
            CaravanCommodityGlyph(commodity: commodity, size: 38)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(commodity.name)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    CaravanTrendArrow(trend: trend, size: 12)
                }
                HStack(spacing: 8) {
                    Text("Tier \(commodity.tier)")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textMuted)
                    if owned > 0 {
                        Text("Holding \(owned)")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(CaravanPalette.teal)
                    }
                }
            }

            Spacer(minLength: 0)

            // Buy button.
            Button { onTap(true) } label: {
                tradeChip(label: "Buy", value: buy, fill: CaravanPalette.terracotta)
            }
            .buttonStyle(.plain)

            // Sell button (dim when nothing to sell).
            Button { onTap(false) } label: {
                tradeChip(label: "Sell", value: sell, fill: owned > 0 ? CaravanPalette.teal : CaravanPalette.lock)
            }
            .buttonStyle(.plain)
            .disabled(owned == 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .caravanPanel()
    }

    private func tradeChip(label: String, value: Int, fill: Color) -> some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundColor(.white.opacity(0.9))
            Text(CaravanFmt.grouped(value))
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
        }
        .frame(width: 58)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous).fill(fill)
        )
    }
}

// MARK: - Trade sheet (buy / sell with a quantity stepper)

struct TradeSheet: View {
    @EnvironmentObject var store: CaravanStore
    @Environment(\.presentationMode) var presentationMode
    let commodityId: Int
    @State var isBuying: Bool
    @State private var qty: Int = 1

    var body: some View {
        let commodity = CaravanCommodities.byId(commodityId)
        let unit = isBuying
            ? store.buyPrice(commodity: commodityId, town: store.save.currentTownId)
            : store.sellPrice(commodity: commodityId, town: store.save.currentTownId)
        let owned = store.cargoQty(commodityId)
        let maxQty = isBuying
            ? min(store.cargoFree, unit > 0 ? store.save.gold / unit : 0)
            : owned

        ZStack {
            CaravanBackground()
            VStack(spacing: 18) {
                Capsule().fill(CaravanPalette.panelRaised).frame(width: 40, height: 5).padding(.top, 10)

                HStack(spacing: 12) {
                    CaravanCommodityGlyph(commodity: commodity, size: 50)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(commodity.name)
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(CaravanPalette.textPrimary)
                        Text("Base value \(commodity.basePrice)g • Tier \(commodity.tier)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(CaravanPalette.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 22)

                // Buy / Sell segmented toggle.
                HStack(spacing: 0) {
                    segButton("Buy", true, CaravanPalette.terracotta)
                    segButton("Sell", false, CaravanPalette.teal)
                }
                .padding(3)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(CaravanPalette.panelDeep))
                .padding(.horizontal, 22)

                VStack(spacing: 10) {
                    infoLine("Unit price", CaravanFmt.gold(unit))
                    infoLine(isBuying ? "Gold available" : "You hold", isBuying ? CaravanFmt.gold(store.save.gold) : "\(owned)")
                    infoLine("Cargo space", "\(store.cargoFree) free of \(store.capacity)")
                }
                .padding(.horizontal, 22)

                // Quantity stepper.
                VStack(spacing: 10) {
                    Text("Quantity")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.textMuted)
                    HStack(spacing: 16) {
                        stepBtn("–") { qty = max(1, qty - 1) }
                        Text("\(min(qty, max(1, maxQty)))")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(CaravanPalette.textPrimary)
                            .frame(minWidth: 70)
                        stepBtn("+") { qty = min(max(1, maxQty), qty + 1) }
                    }
                    HStack(spacing: 10) {
                        quickBtn("1") { qty = 1 }
                        quickBtn("5") { qty = min(max(1, maxQty), 5) }
                        quickBtn("Max") { qty = max(1, maxQty) }
                    }
                }

                let effQty = min(qty, max(0, maxQty))
                let total = effQty * unit

                Button {
                    if isBuying { store.buy(commodity: commodityId, qty: effQty) }
                    else { store.sell(commodity: commodityId, qty: effQty) }
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Text(isBuying ? "Buy \(effQty) for \(CaravanFmt.gold(total))"
                                  : "Sell \(effQty) for \(CaravanFmt.gold(total))")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(effQty > 0 ? (isBuying ? CaravanPalette.terracotta : CaravanPalette.teal) : CaravanPalette.lock)
                        )
                }
                .buttonStyle(.plain)
                .disabled(effQty <= 0)
                .padding(.horizontal, 22)

                Spacer(minLength: 8)
            }
        }
        .onAppear { qty = min(max(1, maxQty), max(1, qty)) }
    }

    private func segButton(_ title: String, _ buying: Bool, _ color: Color) -> some View {
        Button {
            isBuying = buying
            qty = 1
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(isBuying == buying ? .white : CaravanPalette.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isBuying == buying ? color : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    private func infoLine(_ label: String, _ value: String) -> some View {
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

    private func stepBtn(_ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
                .frame(width: 52, height: 52)
                .background(Circle().fill(CaravanPalette.panel).overlay(Circle().stroke(CaravanPalette.panelRaised, lineWidth: 1)))
        }
        .buttonStyle(.plain)
    }

    private func quickBtn(_ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.teal)
                .padding(.horizontal, 16)
                .padding(.vertical, 7)
                .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(CaravanPalette.panelDeep))
        }
        .buttonStyle(.plain)
    }
}
