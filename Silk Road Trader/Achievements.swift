import Foundation

/// One achievement: stable id, display strings, a target `goal`, and a `progress` closure that
/// reads the live store. Only the unlocked flag is persisted (CaravanStore.unlocked); progress is
/// always recomputed so it survives resets.
struct CaravanAchievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let goal: Int
    let progress: (CaravanStore) -> Int
    let category: String
}

enum CaravanAchievements {
    static let all: [CaravanAchievement] = [

        // MARK: Trading
        CaravanAchievement(id: "first_trade", title: "First Trade",
            detail: "Complete your first buy or sell.", goal: 1,
            progress: { $0.save.stats.tradesCount }, category: "Trading"),
        CaravanAchievement(id: "profit_100", title: "Turning a Profit",
            detail: "Earn 100g profit on a single sale.", goal: 100,
            progress: { $0.save.stats.bestSingleProfit }, category: "Trading"),
        CaravanAchievement(id: "profit_1000", title: "Corner the Market",
            detail: "Earn 1,000g profit on a single sale.", goal: 1000,
            progress: { $0.save.stats.bestSingleProfit }, category: "Trading"),
        CaravanAchievement(id: "profit_5000", title: "Master Speculator",
            detail: "Earn 5,000g profit on a single sale.", goal: 5000,
            progress: { $0.save.stats.bestSingleProfit }, category: "Trading"),
        CaravanAchievement(id: "trades_50", title: "Busy Merchant",
            detail: "Make 50 trades.", goal: 50,
            progress: { $0.save.stats.tradesCount }, category: "Trading"),
        CaravanAchievement(id: "trades_250", title: "Tireless Dealer",
            detail: "Make 250 trades.", goal: 250,
            progress: { $0.save.stats.tradesCount }, category: "Trading"),
        CaravanAchievement(id: "corners_5", title: "Market Mover",
            detail: "Land 5 sales of 1,000g+ profit each.", goal: 5,
            progress: { $0.save.stats.cornersAchieved }, category: "Trading"),

        // MARK: Wealth tiers
        CaravanAchievement(id: "tier_trader", title: "Trader",
            detail: "Reach a net worth of 2,500g.", goal: 1,
            progress: { $0.netWorthTierIndex >= 1 ? 1 : 0 }, category: "Wealth"),
        CaravanAchievement(id: "tier_merchant", title: "Merchant",
            detail: "Reach a net worth of 8,000g.", goal: 1,
            progress: { $0.netWorthTierIndex >= 2 ? 1 : 0 }, category: "Wealth"),
        CaravanAchievement(id: "tier_baron", title: "Trade Baron",
            detail: "Reach a net worth of 25,000g.", goal: 1,
            progress: { $0.netWorthTierIndex >= 3 ? 1 : 0 }, category: "Wealth"),
        CaravanAchievement(id: "tier_empire", title: "Caravan Empire",
            detail: "Reach a net worth of 75,000g.", goal: 1,
            progress: { $0.netWorthTierIndex >= 4 ? 1 : 0 }, category: "Wealth"),
        CaravanAchievement(id: "gold_10k", title: "Full Coffers",
            detail: "Hold 10,000g in coin at once.", goal: 10000,
            progress: { $0.save.gold }, category: "Wealth"),

        // MARK: Travel
        CaravanAchievement(id: "first_leg", title: "On the Road",
            detail: "Travel your first route.", goal: 1,
            progress: { $0.save.stats.legsTraveled }, category: "Travel"),
        CaravanAchievement(id: "legs_25", title: "Seasoned Wanderer",
            detail: "Travel 25 legs.", goal: 25,
            progress: { $0.save.stats.legsTraveled }, category: "Travel"),
        CaravanAchievement(id: "legs_100", title: "Road Master",
            detail: "Travel 100 legs.", goal: 100,
            progress: { $0.save.stats.legsTraveled }, category: "Travel"),
        CaravanAchievement(id: "towns_5", title: "Far Traveler",
            detail: "Visit 5 different towns.", goal: 5,
            progress: { $0.save.stats.townsVisitedCount }, category: "Travel"),
        CaravanAchievement(id: "towns_all", title: "Whole Silk Road",
            detail: "Visit every town on the map.", goal: CaravanTowns.count,
            progress: { $0.save.stats.townsVisitedCount }, category: "Travel"),
        CaravanAchievement(id: "raid_survive", title: "Held the Line",
            detail: "Survive a bandit raid with your guards.", goal: 1,
            progress: { $0.save.stats.raidsSurvived }, category: "Travel"),

        // MARK: Operations
        CaravanAchievement(id: "first_contract", title: "Under Contract",
            detail: "Complete your first delivery contract.", goal: 1,
            progress: { $0.save.stats.contractsCompleted }, category: "Operations"),
        CaravanAchievement(id: "contracts_10", title: "Reliable Courier",
            detail: "Complete 10 contracts.", goal: 10,
            progress: { $0.save.stats.contractsCompleted }, category: "Operations"),
        CaravanAchievement(id: "first_warehouse", title: "Stockpiler",
            detail: "Build your first warehouse.", goal: 1,
            progress: { store in store.save.towns.contains(where: { $0.hasWarehouse }) ? 1 : 0 }, category: "Operations"),
        CaravanAchievement(id: "capacity_max", title: "Grand Caravan",
            detail: "Fully upgrade cargo capacity.", goal: 8,
            progress: { $0.save.upgrades.capacityLevel }, category: "Operations"),
        CaravanAchievement(id: "reputation_high", title: "Welcome Guest",
            detail: "Reach 60 reputation in any town.", goal: 60,
            progress: { store in store.save.towns.map { $0.reputation }.max() ?? 0 }, category: "Operations"),
    ]

    static func byId(_ id: String) -> CaravanAchievement? {
        all.first { $0.id == id }
    }
    static var count: Int { all.count }
}
