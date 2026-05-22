import SwiftUI

struct AwardsView: View {
    @EnvironmentObject var store: CaravanStore

    private let categories = ["Trading", "Wealth", "Travel", "Operations"]

    var body: some View {
        ZStack {
            CaravanBackground()
            ScrollView {
                VStack(spacing: 16) {
                    tierCard
                    statsCard
                    newsCard
                    ForEach(categories, id: \.self) { cat in
                        achievementGroup(cat)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Awards")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
            }
        }
    }

    // MARK: Tier card

    private var tierCard: some View {
        let idx = store.netWorthTierIndex
        let tier = CaravanTiers.all[idx]
        let next = idx + 1 < CaravanTiers.all.count ? CaravanTiers.all[idx + 1] : nil
        let nw = store.netWorth
        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                CaravanMedalShape(color: CaravanPalette.gold, size: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.name)
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(CaravanPalette.textPrimary)
                    Text("Net worth \(CaravanFmt.grouped(nw))g")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(CaravanPalette.teal)
                }
                Spacer()
            }
            if let next = next {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("Next: \(next.name)")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(CaravanPalette.textSecondary)
                        Spacer()
                        Text("\(CaravanFmt.grouped(next.threshold))g")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(CaravanPalette.textMuted)
                    }
                    GeometryReader { geo in
                        let lo = tier.threshold
                        let hi = next.threshold
                        let frac = hi > lo ? Double(nw - lo) / Double(hi - lo) : 1.0
                        ZStack(alignment: .leading) {
                            Capsule().fill(CaravanPalette.panelRaised)
                            Capsule().fill(CaravanPalette.gold)
                                .frame(width: geo.size.width * CGFloat(max(0, min(1, frac))))
                        }
                    }
                    .frame(height: 9)
                }
            } else {
                Text("You have built a Caravan Empire — the highest rank.")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.gold)
            }
        }
        .padding(16)
        .caravanPanel()
    }

    // MARK: Stats card

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ledger")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            let cols = [GridItem(.flexible()), GridItem(.flexible())]
            LazyVGrid(columns: cols, spacing: 10) {
                statTile("Gold", CaravanFmt.grouped(store.save.gold))
                statTile("Day", "\(store.save.day)")
                statTile("Legs Traveled", "\(store.save.stats.legsTraveled)")
                statTile("Towns Visited", "\(store.save.stats.townsVisitedCount)/\(CaravanTowns.count)")
                statTile("Best Trade", "+\(CaravanFmt.grouped(store.save.stats.bestSingleProfit))g")
                statTile("Contracts Done", "\(store.save.stats.contractsCompleted)")
                statTile("Total Trades", "\(store.save.stats.tradesCount)")
                statTile("Raids Survived", "\(store.save.stats.raidsSurvived)")
                statTile("Achievements", "\(store.achievementsUnlockedCount)/\(CaravanAchievements.count)")
                statTile("Warehouses", "\(store.save.towns.filter { $0.hasWarehouse }.count)")
            }
        }
        .padding(16)
        .caravanPanel()
    }

    private func statTile(_ label: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(CaravanPalette.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(CaravanPalette.panelDeep))
    }

    // MARK: News card

    private var newsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Trade News")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            if store.save.news.isEmpty {
                Text("No news yet. Trade and travel to fill the ledger.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textSecondary)
            } else {
                ForEach(store.save.news.prefix(8)) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Circle().fill(newsColor(item.kind)).frame(width: 7, height: 7).padding(.top, 4)
                        Text(item.text)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(CaravanPalette.textSecondary)
                        Spacer(minLength: 0)
                        Text("D\(item.day)")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(CaravanPalette.textMuted)
                    }
                }
            }
        }
        .padding(16)
        .caravanPanel()
    }

    private func newsColor(_ kind: Int) -> Color {
        switch kind {
        case 1: return CaravanPalette.up
        case 2: return CaravanPalette.down
        default: return CaravanPalette.textMuted
        }
    }

    // MARK: Achievement group

    private func achievementGroup(_ category: String) -> some View {
        let items = CaravanAchievements.all.filter { $0.category == category }
        return VStack(alignment: .leading, spacing: 10) {
            Text(category)
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(CaravanPalette.textPrimary)
            ForEach(items) { ach in
                achievementRow(ach)
            }
        }
    }

    private func achievementRow(_ ach: CaravanAchievement) -> some View {
        let unlocked = store.unlocked.contains(ach.id)
        let progress = min(ach.progress(store), ach.goal)
        return HStack(spacing: 12) {
            CaravanMedalShape(color: unlocked ? CaravanPalette.gold : CaravanPalette.lock, size: 38)
                .opacity(unlocked ? 1 : 0.55)
            VStack(alignment: .leading, spacing: 3) {
                Text(ach.title)
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(unlocked ? CaravanPalette.textPrimary : CaravanPalette.textSecondary)
                Text(ach.detail)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
                    .lineLimit(2)
                if !unlocked && ach.goal > 1 {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(CaravanPalette.panelRaised)
                            Capsule().fill(CaravanPalette.teal)
                                .frame(width: geo.size.width * CGFloat(progress) / CGFloat(ach.goal))
                        }
                    }
                    .frame(height: 5)
                }
            }
            Spacer(minLength: 0)
            if unlocked {
                Text("Done")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(CaravanPalette.success))
            } else if ach.goal > 1 {
                Text("\(progress)/\(ach.goal)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textMuted)
            }
        }
        .padding(12)
        .caravanPanel()
    }
}
