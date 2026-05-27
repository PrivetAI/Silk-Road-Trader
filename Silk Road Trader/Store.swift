import Foundation
import SwiftUI

// MARK: - Game store: state, market engine, travel, contracts, persistence.

final class CaravanStore: ObservableObject {
    @Published var save: CaravanSave
    @Published var settings: CaravanSettings
    @Published var onboardingDone: Bool

    @Published private(set) var unlocked: Set<String>
    @Published var lastUnlocked: [String] = []

    // Transient: the most recent travel outcome, surfaced as a sheet by CaravanView.
    @Published var pendingTravelOutcome: CaravanTravelOutcome?

    private let saveKey = "cte.save.v1"
    private let settingsKey = "cte.settings.v1"
    private let onboardingKey = "cte.onboarding.v1"
    private let achievementsKey = "cte.achievements.v1"

    init() {
        let d = UserDefaults.standard

        if let data = d.data(forKey: "cte.save.v1"),
           let decoded = try? JSONDecoder().decode(CaravanSave.self, from: data) {
            save = decoded
        } else {
            save = CaravanSave(worldSeed: CaravanStore.freshSeed())
        }

        if let data = d.data(forKey: "cte.settings.v1"),
           let decoded = try? JSONDecoder().decode(CaravanSettings.self, from: data) {
            settings = decoded
        } else {
            settings = CaravanSettings()
        }

        onboardingDone = d.bool(forKey: "cte.onboarding.v1")

        if let data = d.data(forKey: "cte.achievements.v1"),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            unlocked = decoded
        } else {
            unlocked = []
        }

        // Bootstrap day-1 content so a fresh world is immediately playable.
        bootstrapWorld()
        evaluateAchievements()
    }

    private static func freshSeed() -> UInt64 {
        // Seed from wall clock once; thereafter deterministic. Not Hasher-based.
        let t = UInt64(Date().timeIntervalSince1970 * 1000.0)
        var rng = CaravanRandom(0xA5A5_5A5A, t)
        return rng.next() | 1
    }

    // MARK: - Persistence

    private func saveGame() {
        if let data = try? JSONEncoder().encode(save) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }

    func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    func markOnboardingDone() {
        onboardingDone = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }

    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(unlocked) {
            UserDefaults.standard.set(data, forKey: achievementsKey)
        }
    }

    func resetProgress() {
        save = CaravanSave(worldSeed: CaravanStore.freshSeed())
        unlocked = []
        lastUnlocked = []
        bootstrapWorld()
        saveGame()
        saveAchievements()
    }

    // MARK: - Convenience accessors

    var currentTown: CaravanTown { CaravanTowns.byId(save.currentTownId) }

    func townState(_ id: Int) -> CaravanTownState {
        if id >= 0 && id < save.towns.count { return save.towns[id] }
        return CaravanTownState()
    }

    // MARK: - Market pricing

    /// Effective unit price for a commodity in a town on the current day.
    /// = base × townModifier × seeded daily drift × event spike × reputation discount factor.
    func price(commodity cid: Int, town tid: Int) -> Int {
        return price(commodity: cid, town: tid, day: save.day)
    }

    func price(commodity cid: Int, town tid: Int, day: Int) -> Int {
        let commodity = CaravanCommodities.byId(cid)
        let town = CaravanTowns.byId(tid)
        let mod = (cid >= 0 && cid < town.modifiers.count) ? town.modifiers[cid] : 1.0

        // Deterministic daily drift: a smooth-ish multiplier from worldSeed + town + commodity + day.
        // Tier raises volatility.
        let volatility = 0.10 + Double(commodity.tier) * 0.06
        var rng = CaravanRandom(save.worldSeed, UInt64(tid + 1), UInt64(cid + 1), UInt64(day))
        let drift = 1.0 + rng.double(-volatility, volatility)

        // Slow seasonal wave (also deterministic from day) so trends persist a few days.
        var waveRng = CaravanRandom(save.worldSeed, UInt64(cid + 101), UInt64(day / 4))
        let wave = 1.0 + waveRng.double(-0.06, 0.06)

        var multiplier = mod * drift * wave

        // Active market event spikes/crashes.
        for ev in save.events where ev.townId == tid && ev.commodityId == cid {
            if day >= ev.startDay && day <= ev.endDay {
                multiplier *= ev.isShortage ? 1.8 : 0.55
            }
        }

        let raw = Double(commodity.basePrice) * multiplier
        return max(1, Int(raw.rounded()))
    }

    /// Buy price the player pays (slightly above mid, improved a touch by reputation).
    func buyPrice(commodity cid: Int, town tid: Int) -> Int {
        let mid = price(commodity: cid, town: tid)
        let rep = Double(townState(tid).reputation)
        let spread = 0.08 - rep / 100.0 * 0.05      // 8% down to 3% with full rep
        return max(1, Int((Double(mid) * (1.0 + spread)).rounded()))
    }

    /// Sell price the player receives (slightly below mid, improved by reputation).
    func sellPrice(commodity cid: Int, town tid: Int) -> Int {
        let mid = price(commodity: cid, town: tid)
        let rep = Double(townState(tid).reputation)
        let spread = 0.08 - rep / 100.0 * 0.05
        return max(1, Int((Double(mid) * (1.0 - spread)).rounded()))
    }

    /// Trend vs a few days ago: -1 down, 0 flat, 1 up.
    func trend(commodity cid: Int, town tid: Int) -> Int {
        let now = price(commodity: cid, town: tid, day: save.day)
        let past = price(commodity: cid, town: tid, day: max(1, save.day - 3))
        if now > Int(Double(past) * 1.04) { return 1 }
        if now < Int(Double(past) * 0.96) { return -1 }
        return 0
    }

    // MARK: - Capacity / cargo

    var capacity: Int { 12 + save.upgrades.capacityLevel * 6 }

    var cargoUsed: Int { save.inventory.reduce(0) { $0 + $1.qty } }

    var cargoFree: Int { max(0, capacity - cargoUsed) }

    func cargoQty(_ cid: Int) -> Int {
        save.inventory.first(where: { $0.commodityId == cid })?.qty ?? 0
    }

    // MARK: - Trading

    @discardableResult
    func buy(commodity cid: Int, qty rawQty: Int) -> Bool {
        let unit = buyPrice(commodity: cid, town: save.currentTownId)
        let maxByGold = unit > 0 ? save.gold / unit : 0
        let qty = min(rawQty, min(cargoFree, maxByGold))
        guard qty > 0 else { return false }
        let cost = qty * unit
        save.gold -= cost
        if let idx = save.inventory.firstIndex(where: { $0.commodityId == cid }) {
            let existing = save.inventory[idx]
            let totalQty = existing.qty + qty
            let totalCost = existing.avgCost * existing.qty + cost
            save.inventory[idx].qty = totalQty
            save.inventory[idx].avgCost = totalQty > 0 ? totalCost / totalQty : unit
        } else {
            save.inventory.append(CaravanCargo(commodityId: cid, qty: qty, avgCost: unit))
        }
        save.stats.tradesCount += 1
        feedbackTap()
        afterMutation()
        return true
    }

    @discardableResult
    func sell(commodity cid: Int, qty rawQty: Int) -> Bool {
        guard let idx = save.inventory.firstIndex(where: { $0.commodityId == cid }) else { return false }
        let have = save.inventory[idx]
        let qty = min(rawQty, have.qty)
        guard qty > 0 else { return false }
        let unit = sellPrice(commodity: cid, town: save.currentTownId)
        let revenue = qty * unit
        let profit = revenue - have.avgCost * qty
        save.gold += revenue
        save.inventory[idx].qty -= qty
        if save.inventory[idx].qty <= 0 {
            save.inventory.remove(at: idx)
        }
        save.stats.tradesCount += 1
        if profit > save.stats.bestSingleProfit { save.stats.bestSingleProfit = profit }
        if profit >= 1000 { save.stats.cornersAchieved += 1 }
        // Selling builds a little reputation in this town.
        bumpReputation(town: save.currentTownId, by: max(1, qty / 4))
        feedbackTap()
        afterMutation()
        return true
    }

    // MARK: - Warehouses

    var warehouseCost: Int { 1200 }

    @discardableResult
    func buyWarehouse(town tid: Int) -> Bool {
        guard tid >= 0 && tid < save.towns.count else { return false }
        guard !save.towns[tid].hasWarehouse, save.gold >= warehouseCost else { return false }
        save.gold -= warehouseCost
        save.towns[tid].hasWarehouse = true
        addNews("Built a warehouse in \(CaravanTowns.byId(tid).name).", kind: 0)
        afterMutation()
        return true
    }

    /// Move goods from caravan into the current town's warehouse.
    @discardableResult
    func storeCargo(commodity cid: Int, qty rawQty: Int) -> Bool {
        let tid = save.currentTownId
        guard tid >= 0 && tid < save.towns.count, save.towns[tid].hasWarehouse else { return false }
        guard let idx = save.inventory.firstIndex(where: { $0.commodityId == cid }) else { return false }
        let qty = min(rawQty, save.inventory[idx].qty)
        guard qty > 0 else { return false }
        let avg = save.inventory[idx].avgCost
        save.inventory[idx].qty -= qty
        if save.inventory[idx].qty <= 0 { save.inventory.remove(at: idx) }
        if let widx = save.towns[tid].warehouse.firstIndex(where: { $0.commodityId == cid }) {
            let ex = save.towns[tid].warehouse[widx]
            let tq = ex.qty + qty
            let tc = ex.avgCost * ex.qty + avg * qty
            save.towns[tid].warehouse[widx].qty = tq
            save.towns[tid].warehouse[widx].avgCost = tq > 0 ? tc / tq : avg
        } else {
            save.towns[tid].warehouse.append(CaravanCargo(commodityId: cid, qty: qty, avgCost: avg))
        }
        afterMutation()
        return true
    }

    /// Withdraw goods from current town's warehouse back into the caravan (respects capacity).
    @discardableResult
    func withdrawCargo(commodity cid: Int, qty rawQty: Int) -> Bool {
        let tid = save.currentTownId
        guard tid >= 0 && tid < save.towns.count, save.towns[tid].hasWarehouse else { return false }
        guard let widx = save.towns[tid].warehouse.firstIndex(where: { $0.commodityId == cid }) else { return false }
        let qty = min(rawQty, min(save.towns[tid].warehouse[widx].qty, cargoFree))
        guard qty > 0 else { return false }
        let avg = save.towns[tid].warehouse[widx].avgCost
        save.towns[tid].warehouse[widx].qty -= qty
        if save.towns[tid].warehouse[widx].qty <= 0 { save.towns[tid].warehouse.remove(at: widx) }
        if let idx = save.inventory.firstIndex(where: { $0.commodityId == cid }) {
            let ex = save.inventory[idx]
            let tq = ex.qty + qty
            let tc = ex.avgCost * ex.qty + avg * qty
            save.inventory[idx].qty = tq
            save.inventory[idx].avgCost = tq > 0 ? tc / tq : avg
        } else {
            save.inventory.append(CaravanCargo(commodityId: cid, qty: qty, avgCost: avg))
        }
        afterMutation()
        return true
    }

    // MARK: - Upgrades

    func upgradeCost(_ kind: Int, level: Int) -> Int {
        // kind: 0 capacity, 1 speed, 2 guard
        let base: Int
        switch kind {
        case 0: base = 600
        case 1: base = 800
        default: base = 700
        }
        // Cost grows ~1.7x per level.
        var cost = Double(base)
        for _ in 0..<level { cost *= 1.7 }
        return Int(cost.rounded())
    }

    func capacityMaxed() -> Bool { save.upgrades.capacityLevel >= 8 }
    func speedMaxed() -> Bool { save.upgrades.speedLevel >= 6 }
    func guardMaxed() -> Bool { save.upgrades.guardLevel >= 6 }

    @discardableResult
    func buyUpgrade(_ kind: Int) -> Bool {
        let level: Int
        switch kind {
        case 0: level = save.upgrades.capacityLevel
        case 1: level = save.upgrades.speedLevel
        default: level = save.upgrades.guardLevel
        }
        let maxed: Bool = (kind == 0 ? capacityMaxed() : (kind == 1 ? speedMaxed() : guardMaxed()))
        if maxed { return false }
        let cost = upgradeCost(kind, level: level)
        guard save.gold >= cost else { return false }
        save.gold -= cost
        switch kind {
        case 0: save.upgrades.capacityLevel += 1
        case 1: save.upgrades.speedLevel += 1
        default: save.upgrades.guardLevel += 1
        }
        let label = kind == 0 ? "cargo capacity" : (kind == 1 ? "caravan speed" : "guard strength")
        addNews("Upgraded \(label).", kind: 1)
        feedbackSuccess()
        afterMutation()
        return true
    }

    // MARK: - Travel

    /// Days a leg actually costs given current speed upgrades.
    func legDays(route: CaravanRoute) -> Int {
        let reduction = save.upgrades.speedLevel      // -1 day per speed level
        return max(1, route.days - reduction)
    }

    func travel(to destTownId: Int) {
        guard destTownId != save.currentTownId else { return }
        guard let route = CaravanRoutes.route(from: save.currentTownId, to: destTownId) else { return }
        let baseDays = legDays(route: route)

        // Resolve a seeded travel event for this leg (deterministic from seed+leg+day).
        let outcome = rollTravelEvent(route: route, dest: destTownId)
        let totalDays = baseDays + outcome.extraDays

        save.day += totalDays
        save.gold = max(0, save.gold + outcome.goldDelta)
        save.currentTownId = destTownId
        save.stats.legsTraveled += 1
        if destTownId < 32 { save.stats.townsVisitedMask |= (UInt32(1) << UInt32(destTownId)) }

        // Arrival: small reputation for visiting.
        bumpReputation(town: destTownId, by: 1)

        // Roll forward world systems for the new day.
        rollMarketEvents()
        refreshContracts()
        expireOverdueContracts()

        // News + transient outcome.
        if outcome.kind != .safe {
            addNews(outcome.title + " — " + outcome.detail, kind: outcome.goldDelta < 0 || outcome.extraDays > 0 ? 2 : 1)
        }
        pendingTravelOutcome = outcome
        if outcome.kind == .bandits && outcome.defended {
            save.stats.raidsSurvived += 1
        }

        feedbackTap()
        afterMutation()
    }

    private func rollTravelEvent(route: CaravanRoute, dest: Int) -> CaravanTravelOutcome {
        // id uses pre-travel day so it is unique per leg and reproducible on reload.
        let legId = save.day
        var rng = CaravanRandom(save.worldSeed, UInt64(route.id + 1), UInt64(save.day), 0xE7E7)
        let roll = rng.unit()
        let guardStrength = save.upgrades.guardLevel

        if roll < 0.16 {
            // Bandits: guards mitigate. Defense chance scales with guard level.
            let guardDefended = rng.unit() < (0.30 + Double(guardStrength) * 0.11)
            if guardDefended {
                return CaravanTravelOutcome(id: legId, kind: .bandits, title: "Bandit Ambush",
                    detail: "Your guards drove the raiders off — no losses.",
                    goldDelta: 0, extraDays: 0, defended: true)
            } else {
                // Lose some gold (toll) proportional to wealth, capped.
                let loss = min(save.gold / 6, rng.int(40, 220))
                return CaravanTravelOutcome(id: legId, kind: .bandits, title: "Bandit Raid",
                    detail: "Raiders seized \(CaravanFmt.gold(loss)) in goods and coin.",
                    goldDelta: -loss, extraDays: 0, defended: false)
            }
        } else if roll < 0.28 {
            // Sandstorm: lose a day.
            return CaravanTravelOutcome(id: legId, kind: .sandstorm, title: "Sandstorm",
                detail: "A wall of sand cost you an extra day on the trail.",
                goldDelta: 0, extraDays: 1, defended: false)
        } else if roll < 0.40 {
            // Oasis / lucky caravan: bonus gold.
            let bonus = rng.int(30, 160)
            return CaravanTravelOutcome(id: legId, kind: .oasis, title: "Lucky Caravan",
                detail: "You traded camp gossip for \(CaravanFmt.gold(bonus)).",
                goldDelta: bonus, extraDays: 0, defended: false)
        } else if roll < 0.50 {
            // Merchant tip: reveal a good worth selling at destination.
            let cid = rng.int(0, CaravanCommodities.count - 1)
            let name = CaravanCommodities.byId(cid).name
            return CaravanTravelOutcome(id: legId, kind: .tip, title: "Merchant Tip",
                detail: "A trader hints \(name) is fetching high prices in \(CaravanTowns.byId(dest).name).",
                goldDelta: 0, extraDays: 0, defended: false)
        }
        return CaravanTravelOutcome(id: legId, kind: .safe, title: "Safe Passage",
            detail: "An uneventful journey.", goldDelta: 0, extraDays: 0, defended: false)
    }

    // MARK: - Market events

    private func bootstrapWorld() {
        if save.events.isEmpty && save.lastEventGenDay == 0 {
            rollMarketEvents(force: true)
        }
        if save.contracts.isEmpty && save.lastContractGenDay == 0 {
            refreshContracts(force: true)
        }
    }

    func rollMarketEvents(force: Bool = false) {
        // Generate at most once per day.
        if !force && save.lastEventGenDay == save.day { return }
        save.lastEventGenDay = save.day

        // Drop expired events.
        save.events.removeAll { $0.endDay < save.day }

        // Keep up to 4 active. Roll new ones in.
        var rng = CaravanRandom(save.worldSeed, 0x5A1E, UInt64(save.day))
        var guardLoop = 0
        while save.events.count < 4 && guardLoop < 12 {
            guardLoop += 1
            if !rng.chance(0.6) { continue }
            let tid = rng.int(0, CaravanTowns.count - 1)
            let cid = rng.int(0, CaravanCommodities.count - 1)
            // Avoid duplicate town+commodity.
            if save.events.contains(where: { $0.townId == tid && $0.commodityId == cid }) { continue }
            let shortage = rng.chance(0.5)
            let duration = rng.int(4, 9)
            let cname = CaravanCommodities.byId(cid).name
            let tname = CaravanTowns.byId(tid).name
            let headline = shortage
                ? "\(cname) shortage grips \(tname) — prices soar"
                : "\(cname) glut floods \(tname) — prices crash"
            let ev = CaravanMarketEvent(uid: nextUid(), townId: tid, commodityId: cid,
                                        isShortage: shortage, startDay: save.day,
                                        endDay: save.day + duration,
                                        headline: headline)
            save.events.append(ev)
            addNews(headline, kind: shortage ? 1 : 2)
        }
    }

    // MARK: - Contracts

    func refreshContracts(force: Bool = false) {
        // Refresh available contracts roughly every 5 days, keeping accepted ones intact.
        let due = force || save.lastContractGenDay == 0 || (save.day - save.lastContractGenDay) >= 5
        if !due { return }
        save.lastContractGenDay = save.day

        // Keep accepted contracts; clear stale available ones.
        save.contracts.removeAll { !$0.accepted }

        var rng = CaravanRandom(save.worldSeed, 0xC047, UInt64(save.day))
        let target = 4
        var loop = 0
        while availableContracts.count < target && loop < 16 {
            loop += 1
            let cid = rng.int(0, CaravanCommodities.count - 1)
            let commodity = CaravanCommodities.byId(cid)
            // Destination should not be the current town.
            var dest = rng.int(0, CaravanTowns.count - 1)
            if dest == save.currentTownId { dest = (dest + 1) % CaravanTowns.count }
            let qty = rng.int(3, 10)
            let dueIn = rng.int(8, 20)
            // Reward scales with value, quantity and tightness of deadline.
            let baseReward = commodity.basePrice * qty
            let bonus = Int(Double(baseReward) * rng.double(0.6, 1.3)) + 120
            let rewardGold = baseReward + bonus
            let rewardRep = rng.int(4, 12)
            let contract = CaravanContract(uid: nextUid(), commodityId: cid, qty: qty,
                                           destTownId: dest, dueDay: save.day + dueIn,
                                           rewardGold: rewardGold, rewardRep: rewardRep,
                                           accepted: false)
            save.contracts.append(contract)
        }
    }

    var availableContracts: [CaravanContract] { save.contracts.filter { !$0.accepted } }
    var activeContracts: [CaravanContract] { save.contracts.filter { $0.accepted } }

    @discardableResult
    func acceptContract(_ uid: Int) -> Bool {
        guard let idx = save.contracts.firstIndex(where: { $0.uid == uid }) else { return false }
        guard !save.contracts[idx].accepted else { return false }
        // Cap simultaneously-active contracts at 3.
        if activeContracts.count >= 3 { return false }
        save.contracts[idx].accepted = true
        feedbackTap()
        afterMutation()
        return true
    }

    /// Can this active contract be fulfilled right now (at its destination with enough cargo)?
    func canFulfill(_ contract: CaravanContract) -> Bool {
        return contract.accepted &&
            contract.destTownId == save.currentTownId &&
            cargoQty(contract.commodityId) >= contract.qty &&
            save.day <= contract.dueDay
    }

    @discardableResult
    func fulfillContract(_ uid: Int) -> Bool {
        guard let idx = save.contracts.firstIndex(where: { $0.uid == uid }) else { return false }
        let contract = save.contracts[idx]
        guard canFulfill(contract) else { return false }
        // Consume cargo.
        if let cidx = save.inventory.firstIndex(where: { $0.commodityId == contract.commodityId }) {
            save.inventory[cidx].qty -= contract.qty
            if save.inventory[cidx].qty <= 0 { save.inventory.remove(at: cidx) }
        }
        save.gold += contract.rewardGold
        bumpReputation(town: contract.destTownId, by: contract.rewardRep)
        save.stats.contractsCompleted += 1
        save.contracts.remove(at: idx)
        addNews("Delivered \(contract.qty) \(CaravanCommodities.byId(contract.commodityId).name) — earned \(CaravanFmt.gold(contract.rewardGold)).", kind: 1)
        feedbackSuccess()
        afterMutation()
        return true
    }

    private func expireOverdueContracts() {
        let overdue = save.contracts.filter { $0.accepted && save.day > $0.dueDay }
        for c in overdue {
            addNews("Contract for \(c.qty) \(CaravanCommodities.byId(c.commodityId).name) to \(CaravanTowns.byId(c.destTownId).name) expired.", kind: 2)
        }
        save.contracts.removeAll { $0.accepted && save.day > $0.dueDay }
    }

    func contractStatus(_ c: CaravanContract) -> (text: String, color: Color) {
        let left = c.dueDay - save.day
        if left < 0 { return ("Overdue", CaravanPalette.danger) }
        if canFulfill(c) { return ("Ready to deliver", CaravanPalette.success) }
        return ("\(left)d left", left <= 3 ? CaravanPalette.warn : CaravanPalette.textSecondary)
    }

    // MARK: - Reputation

    private func bumpReputation(town tid: Int, by amount: Int) {
        guard tid >= 0 && tid < save.towns.count, amount != 0 else { return }
        save.towns[tid].reputation = min(100, max(0, save.towns[tid].reputation + amount))
    }

    // MARK: - Net worth

    /// Total liquid + inventory + warehouse value at current sell prices in their locations.
    var netWorth: Int {
        var nw = save.gold
        for cargo in save.inventory {
            nw += sellPrice(commodity: cargo.commodityId, town: save.currentTownId) * cargo.qty
        }
        for (tid, ts) in save.towns.enumerated() {
            for cargo in ts.warehouse {
                nw += price(commodity: cargo.commodityId, town: tid) * cargo.qty
            }
        }
        return nw
    }

    var netWorthTierIndex: Int { CaravanTiers.index(forNetWorth: netWorth) }
    var netWorthTierName: String { CaravanTiers.name(forNetWorth: netWorth) }

    // MARK: - News

    private func addNews(_ text: String, kind: Int) {
        let n = CaravanNews(uid: nextUid(), day: save.day, text: text, kind: kind)
        save.news.insert(n, at: 0)
        if save.news.count > 30 { save.news = Array(save.news.prefix(30)) }
    }

    private func nextUid() -> Int {
        let u = save.nextUid
        save.nextUid += 1
        return u
    }

    // MARK: - Post-mutation hook

    private func afterMutation() {
        // Update tier high-water mark for the unlock banner.
        let tier = netWorthTierIndex
        if tier > save.netWorthTier {
            save.netWorthTier = tier
            addNews("You rose to \(CaravanTiers.all[tier].name)!", kind: 1)
        }
        evaluateAchievements()
        saveGame()
    }

    // MARK: - Achievements

    func evaluateAchievements() {
        var newly: [String] = []
        for ach in CaravanAchievements.all where !unlocked.contains(ach.id) {
            if ach.progress(self) >= ach.goal {
                unlocked.insert(ach.id)
                newly.append(ach.id)
            }
        }
        if !newly.isEmpty {
            lastUnlocked.append(contentsOf: newly)
            saveAchievements()
        }
    }

    var achievementsUnlockedCount: Int {
        CaravanAchievements.all.reduce(0) { $0 + (unlocked.contains($1.id) ? 1 : 0) }
    }

    // MARK: - Feedback

    private func feedbackTap() {
        guard settings.hapticsOn else { return }
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }
    private func feedbackSuccess() {
        guard settings.hapticsOn else { return }
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }
}
