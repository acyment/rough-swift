import CoreGraphics

class ZigZagFiller: HachureFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        var gap = o.hachureGap
        if gap < 0 { gap = o.strokeWidth * ZigzagConstants.defaultGapMultiplier }
        gap = max(gap, 0.1)
        var o2 = o
        o2.hachureGap = gap
        let lines = polygonHachureLines(polygonList, o: &o2)
        let zigZagAngle = (Double.pi / 180) * o.hachureAngle
        let dgx = gap * ZigzagConstants.gapMultiplier * cos(zigZagAngle)
        let dgy = gap * ZigzagConstants.gapMultiplier * sin(zigZagAngle)
        var zigzagLines: [(CGPoint, CGPoint)] = []
        for line in lines {
            let p1 = line.0
            let p2 = line.1
            if lineLength((p1, p2)) > 0 {
                zigzagLines.append((
                    CGPoint(x: p1.x - dgx, y: p1.y + dgy),
                    p2
                ))
                zigzagLines.append((
                    CGPoint(x: p1.x + dgx, y: p1.y - dgy),
                    p2
                ))
            }
        }
        let ops = renderLines(zigzagLines, o: &o)
        return OpSet(type: .fillSketch, ops: ops)
    }
}
