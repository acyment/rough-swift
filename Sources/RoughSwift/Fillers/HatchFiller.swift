import CoreGraphics

class HatchFiller: HachureFiller {
    override func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        var set = _fillPolygons(polygonList, o: &o)
        var o2 = o
        o2.hachureAngle = o.hachureAngle + 90
        let set2 = _fillPolygons(polygonList, o: &o2)
        set.ops.append(contentsOf: set2.ops)
        return set
    }
}
