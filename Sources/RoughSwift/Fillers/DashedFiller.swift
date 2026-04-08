import CoreGraphics

class DashedFiller: BasePatternFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        let lines = polygonHachureLines(polygonList, o: &o)
        return OpSet(type: .fillSketch, ops: dashedLine(lines, o: &o))
    }

    private func dashedLine(_ lines: [(CGPoint, CGPoint)], o: inout ResolvedOptions) -> [Op] {
        let offset = o.dashOffset < 0 ? (o.hachureGap < 0 ? (o.strokeWidth * DashedConstants.defaultGapMultiplier) : o.hachureGap) : o.dashOffset
        let gap = o.dashGap < 0 ? (o.hachureGap < 0 ? (o.strokeWidth * DashedConstants.defaultGapMultiplier) : o.hachureGap) : o.dashGap
        var ops: [Op] = []
        guard offset + gap > 0 else { return ops }
        for line in lines {
            let length = lineLength(line)
            let count = Int(floor(length / (offset + gap)))
            let startOffset = (length + gap - Double(count) * (offset + gap)) / 2
            let (p1, p2) = normalizeLine(line)
            let alpha = atan2(p2.y - p1.y, p2.x - p1.x)
            for i in 0..<count {
                let lstart = Double(i) * (offset + gap)
                let lend = lstart + offset
                let start = CGPoint(
                    x: p1.x + (lstart * cos(alpha)) + (startOffset * cos(alpha)),
                    y: p1.y + lstart * sin(alpha) + (startOffset * sin(alpha))
                )
                let end = CGPoint(
                    x: p1.x + (lend * cos(alpha)) + (startOffset * cos(alpha)),
                    y: p1.y + (lend * sin(alpha)) + (startOffset * sin(alpha))
                )
                ops.append(contentsOf: helper.doubleLineOps(start.x, start.y, end.x, end.y, &o))
            }
        }
        return ops
    }
}
