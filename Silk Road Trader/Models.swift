import Foundation

// MARK: - Settings (cte.settings.v1)

struct CaravanSettings: Codable {
    var soundOn: Bool
    var hapticsOn: Bool

    init(soundOn: Bool = true, hapticsOn: Bool = true) {
        self.soundOn = soundOn
        self.hapticsOn = hapticsOn
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        soundOn = try c.decodeIfPresent(Bool.self, forKey: .soundOn) ?? true
        hapticsOn = try c.decodeIfPresent(Bool.self, forKey: .hapticsOn) ?? true
    }

    enum CodingKeys: String, CodingKey { case soundOn, hapticsOn }
}

// MARK: - Inventory slot (one commodity stack the caravan carries)

struct CaravanCargo: Codable, Identifiable {
    var commodityId: Int
    var qty: Int
    var avgCost: Int        // average gold paid per unit (for profit display)

    var id: Int { commodityId }

    init(commodityId: Int, qty: Int, avgCost: Int) {
        self.commodityId = commodityId
        self.qty = qty
        self.avgCost = avgCost
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        commodityId = try c.decodeIfPresent(Int.self, forKey: .commodityId) ?? 0
        qty = try c.decodeIfPresent(Int.self, forKey: .qty) ?? 0
        avgCost = try c.decodeIfPresent(Int.self, forKey: .avgCost) ?? 0
    }

    enum CodingKeys: String, CodingKey { case commodityId, qty, avgCost }
}

// MARK: - Caravan upgrades

struct CaravanUpgrades: Codable {
    var capacityLevel: Int      // each level adds slots
    var speedLevel: Int         // each level reduces leg days
    var guardLevel: Int         // each level raises raid defense

    init(capacityLevel: Int = 0, speedLevel: Int = 0, guardLevel: Int = 0) {
        self.capacityLevel = capacityLevel
        self.speedLevel = speedLevel
        self.guardLevel = guardLevel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        capacityLevel = try c.decodeIfPresent(Int.self, forKey: .capacityLevel) ?? 0
        speedLevel = try c.decodeIfPresent(Int.self, forKey: .speedLevel) ?? 0
        guardLevel = try c.decodeIfPresent(Int.self, forKey: .guardLevel) ?? 0
    }

    enum CodingKeys: String, CodingKey { case capacityLevel, speedLevel, guardLevel }
}

// MARK: - Per-town persisted state

struct CaravanTownState: Codable {
    var reputation: Int             // 0..100
    var hasWarehouse: Bool
    var warehouse: [CaravanCargo]   // stockpiled goods in this town

    init(reputation: Int = 0, hasWarehouse: Bool = false, warehouse: [CaravanCargo] = []) {
        self.reputation = reputation
        self.hasWarehouse = hasWarehouse
        self.warehouse = warehouse
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        reputation = try c.decodeIfPresent(Int.self, forKey: .reputation) ?? 0
        hasWarehouse = try c.decodeIfPresent(Bool.self, forKey: .hasWarehouse) ?? false
        warehouse = try c.decodeIfPresent([CaravanCargo].self, forKey: .warehouse) ?? []
    }

    enum CodingKeys: String, CodingKey { case reputation, hasWarehouse, warehouse }
}

// MARK: - Market event (shortage / glut) affecting a town + commodity

struct CaravanMarketEvent: Codable, Identifiable {
    var uid: Int
    var townId: Int
    var commodityId: Int
    var isShortage: Bool        // true => price spikes; false => glut crashes price
    var startDay: Int
    var endDay: Int             // inclusive last day active
    var headline: String

    var id: Int { uid }

    init(uid: Int, townId: Int, commodityId: Int, isShortage: Bool, startDay: Int, endDay: Int, headline: String) {
        self.uid = uid
        self.townId = townId
        self.commodityId = commodityId
        self.isShortage = isShortage
        self.startDay = startDay
        self.endDay = endDay
        self.headline = headline
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        uid = try c.decodeIfPresent(Int.self, forKey: .uid) ?? 0
        townId = try c.decodeIfPresent(Int.self, forKey: .townId) ?? 0
        commodityId = try c.decodeIfPresent(Int.self, forKey: .commodityId) ?? 0
        isShortage = try c.decodeIfPresent(Bool.self, forKey: .isShortage) ?? true
        startDay = try c.decodeIfPresent(Int.self, forKey: .startDay) ?? 0
        endDay = try c.decodeIfPresent(Int.self, forKey: .endDay) ?? 0
        headline = try c.decodeIfPresent(String.self, forKey: .headline) ?? ""
    }

    enum CodingKeys: String, CodingKey { case uid, townId, commodityId, isShortage, startDay, endDay, headline }
}

// MARK: - Contract (timed delivery quest)

struct CaravanContract: Codable, Identifiable {
    var uid: Int
    var commodityId: Int
    var qty: Int
    var destTownId: Int
    var dueDay: Int             // must be delivered on/before this day
    var rewardGold: Int
    var rewardRep: Int
    var accepted: Bool         // active vs available

    var id: Int { uid }

    init(uid: Int, commodityId: Int, qty: Int, destTownId: Int, dueDay: Int, rewardGold: Int, rewardRep: Int, accepted: Bool = false) {
        self.uid = uid
        self.commodityId = commodityId
        self.qty = qty
        self.destTownId = destTownId
        self.dueDay = dueDay
        self.rewardGold = rewardGold
        self.rewardRep = rewardRep
        self.accepted = accepted
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        uid = try c.decodeIfPresent(Int.self, forKey: .uid) ?? 0
        commodityId = try c.decodeIfPresent(Int.self, forKey: .commodityId) ?? 0
        qty = try c.decodeIfPresent(Int.self, forKey: .qty) ?? 1
        destTownId = try c.decodeIfPresent(Int.self, forKey: .destTownId) ?? 0
        dueDay = try c.decodeIfPresent(Int.self, forKey: .dueDay) ?? 0
        rewardGold = try c.decodeIfPresent(Int.self, forKey: .rewardGold) ?? 0
        rewardRep = try c.decodeIfPresent(Int.self, forKey: .rewardRep) ?? 0
        accepted = try c.decodeIfPresent(Bool.self, forKey: .accepted) ?? false
    }

    enum CodingKeys: String, CodingKey { case uid, commodityId, qty, destTownId, dueDay, rewardGold, rewardRep, accepted }
}

// MARK: - News feed entry (transient narrative log; persisted small)

struct CaravanNews: Codable, Identifiable {
    var uid: Int
    var day: Int
    var text: String
    var kind: Int           // 0 info, 1 good, 2 bad

    var id: Int { uid }

    init(uid: Int, day: Int, text: String, kind: Int) {
        self.uid = uid
        self.day = day
        self.text = text
        self.kind = kind
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        uid = try c.decodeIfPresent(Int.self, forKey: .uid) ?? 0
        day = try c.decodeIfPresent(Int.self, forKey: .day) ?? 0
        text = try c.decodeIfPresent(String.self, forKey: .text) ?? ""
        kind = try c.decodeIfPresent(Int.self, forKey: .kind) ?? 0
    }

    enum CodingKeys: String, CodingKey { case uid, day, text, kind }
}

// MARK: - Lifetime stats (part of main save)

struct CaravanStats: Codable {
    var legsTraveled: Int
    var townsVisitedMask: UInt32        // bit per town id visited
    var bestSingleProfit: Int
    var contractsCompleted: Int
    var tradesCount: Int
    var raidsSurvived: Int
    var cornersAchieved: Int            // times a single sale earned >= 1000 profit

    init() {
        legsTraveled = 0
        townsVisitedMask = 0
        bestSingleProfit = 0
        contractsCompleted = 0
        tradesCount = 0
        raidsSurvived = 0
        cornersAchieved = 0
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        legsTraveled = try c.decodeIfPresent(Int.self, forKey: .legsTraveled) ?? 0
        townsVisitedMask = try c.decodeIfPresent(UInt32.self, forKey: .townsVisitedMask) ?? 0
        bestSingleProfit = try c.decodeIfPresent(Int.self, forKey: .bestSingleProfit) ?? 0
        contractsCompleted = try c.decodeIfPresent(Int.self, forKey: .contractsCompleted) ?? 0
        tradesCount = try c.decodeIfPresent(Int.self, forKey: .tradesCount) ?? 0
        raidsSurvived = try c.decodeIfPresent(Int.self, forKey: .raidsSurvived) ?? 0
        cornersAchieved = try c.decodeIfPresent(Int.self, forKey: .cornersAchieved) ?? 0
    }

    var townsVisitedCount: Int {
        var n = 0
        var m = townsVisitedMask
        while m != 0 { n += Int(m & 1); m >>= 1 }
        return n
    }

    enum CodingKeys: String, CodingKey {
        case legsTraveled, townsVisitedMask, bestSingleProfit, contractsCompleted, tradesCount, raidsSurvived, cornersAchieved
    }
}

// MARK: - Root save (cte.save.v1)

struct CaravanSave: Codable {
    var worldSeed: UInt64
    var gold: Int
    var day: Int
    var currentTownId: Int
    var inventory: [CaravanCargo]
    var upgrades: CaravanUpgrades
    var towns: [CaravanTownState]
    var events: [CaravanMarketEvent]
    var contracts: [CaravanContract]
    var news: [CaravanNews]
    var stats: CaravanStats
    var netWorthTier: Int
    var nextUid: Int                 // monotonic id source for events/contracts/news
    var lastEventGenDay: Int         // last day market events were rolled
    var lastContractGenDay: Int      // last day contracts were refreshed

    init(worldSeed: UInt64) {
        self.worldSeed = worldSeed
        self.gold = 500
        self.day = 1
        self.currentTownId = 0
        self.inventory = []
        self.upgrades = CaravanUpgrades()
        self.towns = (0..<CaravanTowns.count).map { _ in CaravanTownState() }
        self.events = []
        self.contracts = []
        self.news = []
        self.stats = CaravanStats()
        self.netWorthTier = 0
        self.nextUid = 1
        self.lastEventGenDay = 0
        self.lastContractGenDay = 0
        // Starting town counts as visited.
        if currentTownId < 32 { self.stats.townsVisitedMask |= (UInt32(1) << UInt32(currentTownId)) }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        worldSeed = try c.decodeIfPresent(UInt64.self, forKey: .worldSeed) ?? 0x1234ABCD
        gold = try c.decodeIfPresent(Int.self, forKey: .gold) ?? 500
        day = try c.decodeIfPresent(Int.self, forKey: .day) ?? 1
        currentTownId = try c.decodeIfPresent(Int.self, forKey: .currentTownId) ?? 0
        inventory = try c.decodeIfPresent([CaravanCargo].self, forKey: .inventory) ?? []
        upgrades = try c.decodeIfPresent(CaravanUpgrades.self, forKey: .upgrades) ?? CaravanUpgrades()
        let decodedTowns = try c.decodeIfPresent([CaravanTownState].self, forKey: .towns) ?? []
        if decodedTowns.count == CaravanTowns.count {
            towns = decodedTowns
        } else {
            var t = (0..<CaravanTowns.count).map { _ in CaravanTownState() }
            for i in 0..<min(decodedTowns.count, t.count) { t[i] = decodedTowns[i] }
            towns = t
        }
        events = try c.decodeIfPresent([CaravanMarketEvent].self, forKey: .events) ?? []
        contracts = try c.decodeIfPresent([CaravanContract].self, forKey: .contracts) ?? []
        news = try c.decodeIfPresent([CaravanNews].self, forKey: .news) ?? []
        stats = try c.decodeIfPresent(CaravanStats.self, forKey: .stats) ?? CaravanStats()
        netWorthTier = try c.decodeIfPresent(Int.self, forKey: .netWorthTier) ?? 0
        nextUid = try c.decodeIfPresent(Int.self, forKey: .nextUid) ?? 1
        lastEventGenDay = try c.decodeIfPresent(Int.self, forKey: .lastEventGenDay) ?? 0
        lastContractGenDay = try c.decodeIfPresent(Int.self, forKey: .lastContractGenDay) ?? 0
        // Clamp currentTownId.
        if currentTownId < 0 || currentTownId >= CaravanTowns.count { currentTownId = 0 }
    }

    enum CodingKeys: String, CodingKey {
        case worldSeed, gold, day, currentTownId, inventory, upgrades, towns
        case events, contracts, news, stats, netWorthTier, nextUid, lastEventGenDay, lastContractGenDay
    }
}

// MARK: - Travel outcome (transient, not persisted)

struct CaravanTravelOutcome: Identifiable {
    enum Kind { case safe, bandits, sandstorm, oasis, tip }
    var id: Int          // set to save.day at the time of travel (unique per leg)
    var kind: Kind
    var title: String
    var detail: String
    var goldDelta: Int
    var extraDays: Int
    var defended: Bool   // true only when bandit guards drove raiders off
}
