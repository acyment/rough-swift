import CoreGraphics

class HachureFiller: BasePatternFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        return _fillPolygons(polygonList, o: &o)
    }

    func _fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        let lines = polygonHachureLines(polygonList, o: &o)
        let ops = renderLines(lines, o: &o)
        return OpSet(type: .fillSketch, ops: ops)
    }

    func renderLines(_ lines: [(CGPoint, CGPoint)], o: inout ResolvedOptions) -> [Op] {
        var ops: [Op] = []
        for line in lines {
            ops.append(contentsOf: helper.doubleLineOps(line.0.x, line.0.y, line.1.x, line.1.y, &o))
        }
        return ops
    }
}
