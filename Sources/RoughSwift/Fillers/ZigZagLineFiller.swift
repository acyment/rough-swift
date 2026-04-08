import CoreGraphics

class ZigZagLineFiller: BasePatternFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        let gap = o.hachureGap < 0 ? (o.strokeWidth * 4) : o.hachureGap
        let zo = o.zigzagOffset < 0 ? gap : o.zigzagOffset
        var o2 = o
        o2.hachureGap = gap + zo
        let lines = polygonHachureLines(polygonList, o: &o2)
        return OpSet(type: .fillSketch, ops: zigzagLines(lines, zo: zo, o: &o))
    }

    private func zigzagLines(_ lines: [(CGPoint, CGPoint)], zo: Double, o: inout ResolvedOptions) -> [Op] {
        var ops: [Op] = []
        for line in lines {
            let length = lineLength(line)
            let count = Int((length / (2 * zo)).rounded())
            let (p1, p2) = normalizeLine(line)
            let alpha = atan2(p2.y - p1.y, p2.x - p1.x)
            for i in 0..<count {
                let lstart = Double(i) * 2 * zo
                let lend = Double(i + 1) * 2 * zo
                let dz = sqrt(2 * pow(zo, 2))
                let start = CGPoint(x: p1.x + lstart * cos(alpha), y: p1.y + lstart * sin(alpha))
                let end = CGPoint(x: p1.x + lend * cos(alpha), y: p1.y + lend * sin(alpha))
                let middle = CGPoint(x: start.x + dz * cos(alpha + .pi / 4), y: start.y + dz * sin(alpha + .pi / 4))
                ops.append(contentsOf: helper.doubleLineOps(start.x, start.y, middle.x, middle.y, &o))
                ops.append(contentsOf: helper.doubleLineOps(middle.x, middle.y, end.x, end.y, &o))
            }
        }
        return ops
    }
}
