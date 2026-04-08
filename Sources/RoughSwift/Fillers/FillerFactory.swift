import Foundation

private var fillers: [String: PatternFiller] = [:]

func getFiller(o: ResolvedOptions, helper: RenderHelper) -> PatternFiller {
    let name = o.fillStyle.rawValue
    if let existing = fillers[name] {
        return existing
    }
    let filler: PatternFiller
    switch o.fillStyle {
    case .zigzag:
        filler = ZigZagFiller(helper: helper)
    case .crossHatch:
        filler = HatchFiller(helper: helper)
    case .dots:
        filler = DotFiller(helper: helper)
    case .dashed:
        filler = DashedFiller(helper: helper)
    case .zigzagLine:
        filler = ZigZagLineFiller(helper: helper)
    case .hachure, .solid:
        filler = HachureFiller(helper: helper)
    }
    fillers[name] = filler
    return filler
}
