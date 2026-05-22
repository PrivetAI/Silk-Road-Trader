import Foundation

// Deterministic SplitMix64 PRNG. NEVER uses String.hashValue / Hasher().
// All procedural / random behaviour in the game seeds through this so a reloaded save
// reproduces the exact same markets, events and travel outcomes.
struct CaravanRandom {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    // Combine multiple integer dimensions into one stable seed (worldSeed, townId, day, ...).
    init(_ dimensions: UInt64...) {
        var s: UInt64 = 0x9E3779B97F4A7C15
        for d in dimensions {
            s = CaravanRandom.mix(s ^ d)
        }
        self.state = s
    }

    private static func mix(_ x: UInt64) -> UInt64 {
        var z = x &+ 0x9E3779B97F4A7C15
        z = (z ^ (z &>> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z &>> 27)) &* 0x94D049BB133111EB
        return z ^ (z &>> 31)
    }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z &>> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z &>> 27)) &* 0x94D049BB133111EB
        return z ^ (z &>> 31)
    }

    // Uniform Double in [0, 1).
    mutating func unit() -> Double {
        return Double(next() >> 11) * (1.0 / 9007199254740992.0)
    }

    // Uniform Double in [lo, hi).
    mutating func double(_ lo: Double, _ hi: Double) -> Double {
        return lo + (hi - lo) * unit()
    }

    // Uniform Int in [lo, hi] inclusive.
    mutating func int(_ lo: Int, _ hi: Int) -> Int {
        if hi <= lo { return lo }
        let span = UInt64(hi - lo + 1)
        return lo + Int(next() % span)
    }

    // True with probability p (0..1).
    mutating func chance(_ p: Double) -> Bool {
        return unit() < p
    }
}

// Stable, seed-free helper for turning a string id into a UInt64 dimension
// (FNV-1a — fully deterministic, not Swift's randomized Hasher).
func caravanStableHash(_ s: String) -> UInt64 {
    var h: UInt64 = 0xCBF29CE484222325
    for byte in s.utf8 {
        h = (h ^ UInt64(byte)) &* 0x100000001B3
    }
    return h
}
