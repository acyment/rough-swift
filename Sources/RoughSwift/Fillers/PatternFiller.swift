import CoreGraphics

protocol PatternFiller: AnyObject {
    func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet
}

struct RenderHelper {
    var randOffset: (_ x: Double, _ o: inout ResolvedOptions) -> Double
    var randOffsetWithRange: (_ min: Double, _ max: Double, _ o: inout ResolvedOptions) -> Double
    var ellipse: (_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ o: inout ResolvedOptions) -> OpSet
    var doubleLineOps: (_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ o: inout ResolvedOptions) -> [Op]
}

// MARK: - Base Pattern Filler

/// Base class for all pattern fillers providing common helper infrastructure.
/// Eliminates duplication of `helper` property and `init(helper:)` across filler implementations.
class BasePatternFiller: PatternFiller {
    let helper: RenderHelper
    
    init(helper: RenderHelper) {
        self.helper = helper
    }
    
    /// Subclasses must implement this method.
    /// Default implementation raises a fatal error.
    func fillPolygons(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        fatalError("Subclasses must implement fillPolygons(_:o:)")
    }
}

// MARK: - polygonHachureLines wrapper

func polygonHachureLines(_ polygonList: [[CGPoint]], o: inout ResolvedOptions) -> [(CGPoint, CGPoint)] {
    let angle = o.hachureAngle + 90
    var gap = o.hachureGap
    if gap < 0 {
        gap = o.strokeWidth * 4
    }
    gap = Double(Int(max(gap, 0.1).rounded()))
    var skipOffset: Double = 1
    if o.roughness >= 1 {
        if Renderer.random(&o) > 0.7 {
            skipOffset = gap
        }
    }
    return hachureLines(polygons: polygonList, gap: gap, angle: angle, stepOffset: max(skipOffset, 1))
}
