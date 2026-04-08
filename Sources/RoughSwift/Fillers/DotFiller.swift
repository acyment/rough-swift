import CoreGraphics

class DotFiller: BasePatternFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        var o2 = o
        o2.hachureAngle = 0
        let lines = polygonHachureLines(polygonList, o: &o2)
        return dotsOnLines(lines, o: &o)
    }

    private func dotsOnLines(_ lines: [(CGPoint, CGPoint)], o: inout ResolvedOptions) -> OpSet {
        var ops: [Op] = []
        var gap = o.hachureGap
        if gap < 0 { gap = o.strokeWidth * DotConstants.defaultGapMultiplier }
        gap = max(gap, 0.1)
        var fweight = o.fillWeight
        if fweight < 0 { fweight = o.strokeWidth / 2 }
        let ro = gap / DotConstants.randomOffsetDivisor
        for line in lines {
            let length = lineLength(line)
            let dl = length / gap
            let count = max(Int(ceil(dl)) - 1, 0)
            let offset = length - Double(count) * gap
            let x = ((line.0.x + line.1.x) / 2) - (gap / 4)
            let minY = min(line.0.y, line.1.y)
            for i in 0..<count {
                let y = minY + offset + Double(i) * gap
                // Fix JS bug: use seeded PRNG instead of Math.random()
                let cx = (x - ro) + Renderer.random(&o) * 2 * ro
                let cy = (y - ro) + Renderer.random(&o) * 2 * ro
                let el = helper.ellipse(cx, cy, fweight, fweight, &o)
                ops.append(contentsOf: el.ops)
            }
        }
        return OpSet(type: .fillSketch, ops: ops)
    }
}
