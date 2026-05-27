import SwiftUI

// MARK: - Commodities

/// A tradable good. `basePrice` anchors its value; the effective market price is derived from
/// base × townModifier × seeded daily drift × event spikes (see CaravanStore.price).
struct CaravanCommodity: Identifiable {
    let id: Int
    let name: String
    let basePrice: Int
    let tier: Int           // 1 = common, 2 = mid, 3 = luxury (affects volatility & profit)
    let color: Color
}

enum CaravanCommodities {
    // 20 commodities spanning the silk road. Tier raises volatility and value.
    static let all: [CaravanCommodity] = [
        CaravanCommodity(id: 0,  name: "Salt",      basePrice: 8,   tier: 1, color: Color(red: 0.86, green: 0.86, blue: 0.82)),
        CaravanCommodity(id: 1,  name: "Wool",      basePrice: 14,  tier: 1, color: Color(red: 0.80, green: 0.74, blue: 0.62)),
        CaravanCommodity(id: 2,  name: "Iron",      basePrice: 18,  tier: 1, color: Color(red: 0.55, green: 0.57, blue: 0.60)),
        CaravanCommodity(id: 3,  name: "Olive Oil", basePrice: 22,  tier: 1, color: Color(red: 0.66, green: 0.69, blue: 0.30)),
        CaravanCommodity(id: 4,  name: "Wine",      basePrice: 28,  tier: 2, color: Color(red: 0.55, green: 0.18, blue: 0.27)),
        CaravanCommodity(id: 5,  name: "Pepper",    basePrice: 34,  tier: 2, color: Color(red: 0.36, green: 0.26, blue: 0.20)),
        CaravanCommodity(id: 6,  name: "Tea",       basePrice: 40,  tier: 2, color: Color(red: 0.40, green: 0.56, blue: 0.32)),
        CaravanCommodity(id: 7,  name: "Coffee",    basePrice: 46,  tier: 2, color: Color(red: 0.42, green: 0.27, blue: 0.16)),
        CaravanCommodity(id: 8,  name: "Glass",     basePrice: 52,  tier: 2, color: Color(red: 0.50, green: 0.74, blue: 0.78)),
        CaravanCommodity(id: 9,  name: "Dye",       basePrice: 60,  tier: 2, color: Color(red: 0.32, green: 0.30, blue: 0.66)),
        CaravanCommodity(id: 10, name: "Spice",     basePrice: 70,  tier: 2, color: Color(red: 0.82, green: 0.45, blue: 0.16)),
        CaravanCommodity(id: 11, name: "Furs",      basePrice: 84,  tier: 3, color: Color(red: 0.45, green: 0.34, blue: 0.24)),
        CaravanCommodity(id: 12, name: "Incense",   basePrice: 96,  tier: 3, color: Color(red: 0.62, green: 0.52, blue: 0.72)),
        CaravanCommodity(id: 13, name: "Porcelain", basePrice: 112, tier: 3, color: Color(red: 0.78, green: 0.84, blue: 0.90)),
        CaravanCommodity(id: 14, name: "Silk",      basePrice: 130, tier: 3, color: Color(red: 0.85, green: 0.45, blue: 0.55)),
        CaravanCommodity(id: 15, name: "Amber",     basePrice: 150, tier: 3, color: Color(red: 0.88, green: 0.58, blue: 0.18)),
        CaravanCommodity(id: 16, name: "Saffron",   basePrice: 175, tier: 3, color: Color(red: 0.90, green: 0.62, blue: 0.10)),
        CaravanCommodity(id: 17, name: "Coral",     basePrice: 205, tier: 3, color: Color(red: 0.88, green: 0.40, blue: 0.36)),
        CaravanCommodity(id: 18, name: "Gems",      basePrice: 250, tier: 3, color: Color(red: 0.36, green: 0.66, blue: 0.74)),
        CaravanCommodity(id: 19, name: "Jade",      basePrice: 300, tier: 3, color: Color(red: 0.30, green: 0.62, blue: 0.46)),
    ]

    static func byId(_ id: Int) -> CaravanCommodity {
        if id >= 0 && id < all.count { return all[id] }
        return all[0]
    }
    static var count: Int { all.count }
}

// MARK: - Towns

/// A town node on the map. `pos` is normalized 0..1 in both axes (used to lay the node graph out
/// inside any rectangle). `modifiers` are per-commodity price multipliers (cheap < 1, dear > 1).
struct CaravanTown: Identifiable {
    let id: Int
    let name: String
    let region: String
    let pos: CGPoint                 // normalized 0..1
    let specialty: String            // descriptive flavor
    let modifiers: [Double]          // length == commodity count
}

enum CaravanTowns {
    // 16 towns connected by routes (see routes). Modifiers procedurally derived but stored so the
    // identity of each town is stable & legible.
    static let all: [CaravanTown] = build()

    static func byId(_ id: Int) -> CaravanTown {
        if id >= 0 && id < all.count { return all[id] }
        return all[0]
    }
    static var count: Int { all.count }

    private struct Seed {
        let name: String
        let region: String
        let pos: CGPoint
        let specialty: String
        let cheap: [Int]   // commodity ids this town produces cheaply
        let dear: [Int]    // commodity ids this town craves (expensive)
    }

    private static func build() -> [CaravanTown] {
        let seeds: [Seed] = [
            Seed(name: "Tyre Harbor",  region: "Coast",     pos: CGPoint(x: 0.10, y: 0.30), specialty: "Glassblowers and salt pans",
                 cheap: [0, 8, 3], dear: [14, 19, 6]),
            Seed(name: "Cedar Port",   region: "Coast",     pos: CGPoint(x: 0.16, y: 0.62), specialty: "Olive groves & wine presses",
                 cheap: [3, 4, 1], dear: [10, 16, 18]),
            Seed(name: "Saltmarsh",    region: "Coast",     pos: CGPoint(x: 0.08, y: 0.84), specialty: "Coral divers",
                 cheap: [0, 17, 2], dear: [12, 14, 7]),
            Seed(name: "Dunehold",     region: "Deep Sand", pos: CGPoint(x: 0.34, y: 0.18), specialty: "Caravanserai crossroads",
                 cheap: [1, 2, 5], dear: [4, 8, 13]),
            Seed(name: "Mirage Wells", region: "Deep Sand", pos: CGPoint(x: 0.30, y: 0.46), specialty: "Incense burners",
                 cheap: [12, 5, 10], dear: [3, 6, 19]),
            Seed(name: "Oasis Qamar",  region: "Deep Sand", pos: CGPoint(x: 0.40, y: 0.74), specialty: "Date palms & spice",
                 cheap: [10, 5, 16], dear: [2, 9, 13]),
            Seed(name: "Red Mesa",     region: "Highlands", pos: CGPoint(x: 0.54, y: 0.30), specialty: "Iron and amber mines",
                 cheap: [2, 15, 9], dear: [6, 14, 4]),
            Seed(name: "Stonegate",    region: "Highlands", pos: CGPoint(x: 0.58, y: 0.56), specialty: "Dye vats & weavers",
                 cheap: [9, 1, 14], dear: [0, 7, 18]),
            Seed(name: "Cliffwind",    region: "Highlands", pos: CGPoint(x: 0.50, y: 0.86), specialty: "Furriers of the passes",
                 cheap: [11, 1, 2], dear: [10, 8, 16]),
            Seed(name: "Jade Vale",    region: "River",     pos: CGPoint(x: 0.74, y: 0.20), specialty: "Jade carvers & tea hills",
                 cheap: [19, 6, 11], dear: [0, 4, 15]),
            Seed(name: "Lotus Bend",   region: "River",     pos: CGPoint(x: 0.78, y: 0.48), specialty: "Porcelain kilns",
                 cheap: [13, 6, 8], dear: [5, 11, 17]),
            Seed(name: "Reed Crossing",region: "River",     pos: CGPoint(x: 0.70, y: 0.74), specialty: "Tea & coffee houses",
                 cheap: [6, 7, 4], dear: [2, 15, 19]),
            Seed(name: "Sunspire",     region: "Far East",  pos: CGPoint(x: 0.90, y: 0.30), specialty: "Silk looms",
                 cheap: [14, 16, 13], dear: [0, 1, 8]),
            Seed(name: "Ambergate",    region: "Far East",  pos: CGPoint(x: 0.92, y: 0.62), specialty: "Gem cutters",
                 cheap: [18, 15, 17], dear: [3, 6, 1]),
            Seed(name: "Spice Bazaar", region: "Far East",  pos: CGPoint(x: 0.86, y: 0.84), specialty: "The great spice market",
                 cheap: [10, 16, 12], dear: [2, 0, 4]),
            Seed(name: "Frost Pass",   region: "Highlands", pos: CGPoint(x: 0.42, y: 0.04), specialty: "Mountain furs & wool",
                 cheap: [11, 1, 12], dear: [4, 7, 14]),
        ]

        var towns: [CaravanTown] = []
        let n = CaravanCommodities.count
        for (i, s) in seeds.enumerated() {
            var mods = [Double](repeating: 1.0, count: n)
            // Stable per-town baseline jitter so towns differ even outside cheap/dear lists.
            var rng = CaravanRandom(0xC74A, UInt64(i + 1))
            for c in 0..<n {
                mods[c] = rng.double(0.88, 1.14)
            }
            for c in s.cheap { if c >= 0 && c < n { mods[c] = rng.double(0.55, 0.74) } }
            for c in s.dear  { if c >= 0 && c < n { mods[c] = rng.double(1.30, 1.62) } }
            towns.append(CaravanTown(id: i, name: s.name, region: s.region, pos: s.pos,
                                     specialty: s.specialty, modifiers: mods))
        }
        return towns
    }
}

// MARK: - Routes

/// An undirected route between two towns with a base Days cost.
struct CaravanRoute: Identifiable {
    let id: Int
    let a: Int
    let b: Int
    let days: Int           // base days at speed level 0
}

enum CaravanRoutes {
    static let all: [CaravanRoute] = build()

    // adjacency[townId] -> [(neighborTownId, routeId)]
    static let adjacency: [[(Int, Int)]] = buildAdjacency()

    static func neighbors(of town: Int) -> [(Int, Int)] {
        if town >= 0 && town < adjacency.count { return adjacency[town] }
        return []
    }

    static func route(from a: Int, to b: Int) -> CaravanRoute? {
        return all.first { ($0.a == a && $0.b == b) || ($0.a == b && $0.b == a) }
    }

    private static func build() -> [CaravanRoute] {
        // Hand-laid edges form a connected web roughly tracking geography west -> east.
        let edges: [(Int, Int)] = [
            (0, 1), (1, 2), (0, 3), (1, 4), (2, 5),
            (3, 4), (4, 5), (3, 15), (15, 6), (3, 6),
            (4, 6), (5, 8), (4, 7), (5, 8), (6, 7),
            (7, 8), (6, 9), (7, 10), (8, 11), (9, 10),
            (10, 11), (9, 12), (10, 13), (11, 14), (12, 13),
            (13, 14), (6, 10), (8, 12), (5, 11), (9, 6),
        ]
        // Deduplicate undirected pairs.
        var seen = Set<String>()
        var routes: [CaravanRoute] = []
        var rid = 0
        for (a, b) in edges {
            let key = a < b ? "\(a)-\(b)" : "\(b)-\(a)"
            if seen.contains(key) { continue }
            seen.insert(key)
            // Days cost derives from the geographic distance between towns (stable, deterministic).
            let ta = CaravanTowns.all[a].pos
            let tb = CaravanTowns.all[b].pos
            let dx = Double(ta.x - tb.x)
            let dy = Double(ta.y - tb.y)
            let dist = (dx * dx + dy * dy).squareRoot()
            let days = max(2, Int((dist * 16.0).rounded()))
            routes.append(CaravanRoute(id: rid, a: a, b: b, days: days))
            rid += 1
        }
        return routes
    }

    private static func buildAdjacency() -> [[(Int, Int)]] {
        var adj = [[(Int, Int)]](repeating: [], count: CaravanTowns.count)
        for r in all {
            if r.a >= 0 && r.a < adj.count { adj[r.a].append((r.b, r.id)) }
            if r.b >= 0 && r.b < adj.count { adj[r.b].append((r.a, r.id)) }
        }
        return adj
    }
}

// MARK: - Net worth tiers

struct CaravanTier {
    let name: String
    let threshold: Int      // min net worth
}

enum CaravanTiers {
    static let all: [CaravanTier] = [
        CaravanTier(name: "Peddler",       threshold: 0),
        CaravanTier(name: "Trader",        threshold: 2_500),
        CaravanTier(name: "Merchant",      threshold: 8_000),
        CaravanTier(name: "Trade Baron",   threshold: 25_000),
        CaravanTier(name: "Caravan Empire", threshold: 75_000),
    ]

    static func index(forNetWorth nw: Int) -> Int {
        var idx = 0
        for (i, t) in all.enumerated() where nw >= t.threshold { idx = i }
        return idx
    }
    static func name(forNetWorth nw: Int) -> String { all[index(forNetWorth: nw)].name }
}
