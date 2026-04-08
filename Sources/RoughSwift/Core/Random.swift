import Foundation

func randomSeed() -> Int {
    return Int.random(in: 0..<(1 << 31))
}

class Random {
    private var seed: Int

    init(seed: Int) {
        self.seed = seed
    }

    func next() -> Double {
        // Replicate JS: return ((2**31 - 1) & (this.seed = Math.imul(48271, this.seed))) / 2**31
        // JS stores the full signed Math.imul result in seed, only masks for return value
        let s = Int32(truncatingIfNeeded: seed)
        seed = Int(s &* 48271)
        return Double(seed & 0x7FFFFFFF) / Double(1 << 31)
    }
}
