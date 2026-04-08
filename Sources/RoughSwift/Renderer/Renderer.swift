import Foundation
import CoreGraphics

enum Renderer {

    // MARK: - Public shape functions

    static func line(x1: Double, y1: Double, x2: Double, y2: Double, o: inout ResolvedOptions) -> OpSet {
        return OpSet(type: .path, ops: doubleLine(x1: x1, y1: y1, x2: x2, y2: y2, o: &o))
    }

    static func linearPath(points: [CGPoint], close: Bool, o: inout ResolvedOptions) -> OpSet {
        let len = points.count
        if len > 2 {
            var ops: [Op] = []
            for i in 0..<(len - 1) {
                ops.append(contentsOf: doubleLine(
                    x1: points[i].x, y1: points[i].y,
                    x2: points[i + 1].x, y2: points[i + 1].y, o: &o))
            }
            if close {
                ops.append(contentsOf: doubleLine(
                    x1: points[len - 1].x, y1: points[len - 1].y,
                    x2: points[0].x, y2: points[0].y, o: &o))
            }
            return OpSet(type: .path, ops: ops)
        } else if len == 2 {
            return line(x1: points[0].x, y1: points[0].y,
                        x2: points[1].x, y2: points[1].y, o: &o)
        }
        return OpSet(type: .path, ops: [])
    }

    static func polygon(points: [CGPoint], o: inout ResolvedOptions) -> OpSet {
        return linearPath(points: points, close: true, o: &o)
    }

    static func rectangle(x: Double, y: Double, width: Double, height: Double, o: inout ResolvedOptions) -> OpSet {
        let points: [CGPoint] = [
            CGPoint(x: x, y: y),
            CGPoint(x: x + width, y: y),
            CGPoint(x: x + width, y: y + height),
            CGPoint(x: x, y: y + height),
        ]
        return polygon(points: points, o: &o)
    }

    // MARK: - Double line (two-pass sketchy effect)

    static func doubleLine(x1: Double, y1: Double, x2: Double, y2: Double, o: inout ResolvedOptions, filling: Bool = false) -> [Op] {
        let singleStroke = filling ? o.disableMultiStrokeFill : o.disableMultiStroke
        let o1 = _line(x1: x1, y1: y1, x2: x2, y2: y2, o: &o, move: true, overlay: false)
        if singleStroke {
            return o1
        }
        let o2 = _line(x1: x1, y1: y1, x2: x2, y2: y2, o: &o, move: true, overlay: true)
        return o1 + o2
    }

    // MARK: - Core line algorithm

    static func _line(x1: Double, y1: Double, x2: Double, y2: Double, o: inout ResolvedOptions, move: Bool, overlay: Bool) -> [Op] {
        let lengthSq = pow(x1 - x2, 2) + pow(y1 - y2, 2)
        let length = sqrt(lengthSq)

        let roughnessGain = LineThresholds.roughnessGain(forLength: length)

        var offset = o.maxRandomnessOffset
        if (offset * offset * 100) > lengthSq {
            offset = length / 10
        }
        let halfOffset = offset / 2
        let divergePoint = DivergePoint.base + random(&o) * DivergePoint.variation

        var midDispX = o.bowing * o.maxRandomnessOffset * (y2 - y1) / 200
        var midDispY = o.bowing * o.maxRandomnessOffset * (x1 - x2) / 200
        midDispX = _offsetOpt(x: midDispX, o: &o, roughnessGain: roughnessGain)
        midDispY = _offsetOpt(x: midDispY, o: &o, roughnessGain: roughnessGain)

        var ops: [Op] = []
        let preserveVertices = o.preserveVertices

        if move {
            if overlay {
                ops.append(Op(op: .move, data: [
                    x1 + (preserveVertices ? 0 : _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain)),
                    y1 + (preserveVertices ? 0 : _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain)),
                ]))
            } else {
                ops.append(Op(op: .move, data: [
                    x1 + (preserveVertices ? 0 : _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain)),
                    y1 + (preserveVertices ? 0 : _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain)),
                ]))
            }
        }

        if overlay {
            ops.append(Op(op: .bcurveTo, data: [
                midDispX + x1 + (x2 - x1) * divergePoint + _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain),
                midDispY + y1 + (y2 - y1) * divergePoint + _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain),
                midDispX + x1 + 2 * (x2 - x1) * divergePoint + _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain),
                midDispY + y1 + 2 * (y2 - y1) * divergePoint + _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain),
                x2 + (preserveVertices ? 0 : _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain)),
                y2 + (preserveVertices ? 0 : _offsetOpt(x: halfOffset, o: &o, roughnessGain: roughnessGain)),
            ]))
        } else {
            ops.append(Op(op: .bcurveTo, data: [
                midDispX + x1 + (x2 - x1) * divergePoint + _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain),
                midDispY + y1 + (y2 - y1) * divergePoint + _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain),
                midDispX + x1 + 2 * (x2 - x1) * divergePoint + _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain),
                midDispY + y1 + 2 * (y2 - y1) * divergePoint + _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain),
                x2 + (preserveVertices ? 0 : _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain)),
                y2 + (preserveVertices ? 0 : _offsetOpt(x: offset, o: &o, roughnessGain: roughnessGain)),
            ]))
        }

        return ops
    }

    // MARK: - Curve

    static func curve(points inputPoints: [CGPoint], o: inout ResolvedOptions) -> OpSet {
        if inputPoints.isEmpty {
            return OpSet(type: .path, ops: [])
        }
        let o1 = _curveWithOffset(points: inputPoints, offset: 1 * (1 + o.roughness * 0.2), o: &o)
        var altO = cloneOptionsAlterSeed(o)
        let o2 = o.disableMultiStroke ? [] : _curveWithOffset(points: inputPoints, offset: 1.5 * (1 + o.roughness * 0.22), o: &altO)
        return OpSet(type: .path, ops: o1 + o2)
    }

    static func curveMulti(pointsList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        if pointsList.isEmpty {
            return OpSet(type: .path, ops: [])
        }
        var o1 = _curveWithOffset(points: pointsList[0], offset: 1 * (1 + o.roughness * 0.2), o: &o)
        var altO = cloneOptionsAlterSeed(o)
        var o2 = o.disableMultiStroke ? [Op]() : _curveWithOffset(points: pointsList[0], offset: 1.5 * (1 + o.roughness * 0.22), o: &altO)

        for i in 1..<pointsList.count {
            let points = pointsList[i]
            if !points.isEmpty {
                let underlay = _curveWithOffset(points: points, offset: 1 * (1 + o.roughness * 0.2), o: &o)
                altO = cloneOptionsAlterSeed(o)
                let overlay = o.disableMultiStroke ? [Op]() : _curveWithOffset(points: points, offset: 1.5 * (1 + o.roughness * 0.22), o: &altO)
                for item in underlay where item.op != .move { o1.append(item) }
                for item in overlay where item.op != .move { o2.append(item) }
            }
        }
        return OpSet(type: .path, ops: o1 + o2)
    }

    static func _curveWithOffset(points: [CGPoint], offset: Double, o: inout ResolvedOptions) -> [Op] {
        if points.isEmpty { return [] }
        var ps: [[Double]] = []
        ps.append([points[0].x + _offsetOpt(x: offset, o: &o), points[0].y + _offsetOpt(x: offset, o: &o)])
        ps.append([points[0].x + _offsetOpt(x: offset, o: &o), points[0].y + _offsetOpt(x: offset, o: &o)])
        for i in 1..<points.count {
            ps.append([points[i].x + _offsetOpt(x: offset, o: &o), points[i].y + _offsetOpt(x: offset, o: &o)])
            if i == points.count - 1 {
                ps.append([points[i].x + _offsetOpt(x: offset, o: &o), points[i].y + _offsetOpt(x: offset, o: &o)])
            }
        }
        return _curveOps(points: ps, closePoint: nil, o: &o)
    }

    static func _curveOps(points: [[Double]], closePoint: [Double]?, o: inout ResolvedOptions) -> [Op] {
        let len = points.count
        var ops: [Op] = []
        if len > 3 {
            let s = 1 - o.curveTightness
            ops.append(Op(op: .move, data: [points[1][0], points[1][1]]))
            var i = 1
            while (i + 2) < len {
                let cv = points[i]
                let b1 = [cv[0] + (s * points[i + 1][0] - s * points[i - 1][0]) / 6,
                           cv[1] + (s * points[i + 1][1] - s * points[i - 1][1]) / 6]
                let b2 = [points[i + 1][0] + (s * points[i][0] - s * points[i + 2][0]) / 6,
                           points[i + 1][1] + (s * points[i][1] - s * points[i + 2][1]) / 6]
                let b3 = [points[i + 1][0], points[i + 1][1]]
                ops.append(Op(op: .bcurveTo, data: [b1[0], b1[1], b2[0], b2[1], b3[0], b3[1]]))
                i += 1
            }
            if let cp = closePoint, cp.count == 2 {
                let ro = o.maxRandomnessOffset
                ops.append(Op(op: .lineTo, data: [cp[0] + _offsetOpt(x: ro, o: &o), cp[1] + _offsetOpt(x: ro, o: &o)]))
            }
        } else if len == 3 {
            ops.append(Op(op: .move, data: [points[1][0], points[1][1]]))
            ops.append(Op(op: .bcurveTo, data: [
                points[1][0], points[1][1],
                points[2][0], points[2][1],
                points[2][0], points[2][1],
            ]))
        } else if len == 2 {
            ops.append(contentsOf: _line(x1: points[0][0], y1: points[0][1],
                                         x2: points[1][0], y2: points[1][1], o: &o, move: true, overlay: true))
        }
        return ops
    }

    // MARK: - Ellipse

    struct EllipseParams {
        public var rx: Double
        public var ry: Double
        public var increment: Double
    }

    struct EllipseResult {
        public var opset: OpSet
        public var estimatedPoints: [CGPoint]
    }

    static func ellipse(x: Double, y: Double, width: Double, height: Double, o: inout ResolvedOptions) -> OpSet {
        var o = o
        let params = generateEllipseParams(width: width, height: height, o: &o)
        return ellipseWithParams(x: x, y: y, o: &o, ellipseParams: params).opset
    }

    static func generateEllipseParams(width: Double, height: Double, o: inout ResolvedOptions) -> EllipseParams {
        let psq = sqrt(CircleConstants.fullCircle * sqrt((pow(width / 2, 2) + pow(height / 2, 2)) / 2))
        let stepCount = ceil(max(o.curveStepCount, (o.curveStepCount / sqrt(LineThresholds.short)) * psq))
        let increment = CircleConstants.fullCircle / stepCount
        var rx = abs(width / 2)
        var ry = abs(height / 2)
        let curveFitRandomness = 1 - o.curveFitting
        rx += _offsetOpt(x: rx * curveFitRandomness, o: &o)
        ry += _offsetOpt(x: ry * curveFitRandomness, o: &o)
        return EllipseParams(rx: rx, ry: ry, increment: increment)
    }

    static func ellipseWithParams(x: Double, y: Double, o: inout ResolvedOptions, ellipseParams: EllipseParams) -> EllipseResult {
        let (ap1, cp1) = _computeEllipsePoints(
            increment: ellipseParams.increment, cx: x, cy: y,
            rx: ellipseParams.rx, ry: ellipseParams.ry,
            offset: 1,
            overlap: ellipseParams.increment * _offset(min: 0.1, max: _offset(min: 0.4, max: 1, o: &o), o: &o),
            o: &o)

        var o1 = _curveOps(points: ap1, closePoint: nil, o: &o)

        if !o.disableMultiStroke && o.roughness != 0 {
            let (ap2, _) = _computeEllipsePoints(
                increment: ellipseParams.increment, cx: x, cy: y,
                rx: ellipseParams.rx, ry: ellipseParams.ry,
                offset: 1.5, overlap: 0, o: &o)
            let o2 = _curveOps(points: ap2, closePoint: nil, o: &o)
            o1.append(contentsOf: o2)
        }

        let estimatedPoints = cp1.map { CGPoint(x: $0[0], y: $0[1]) }
        return EllipseResult(
            opset: OpSet(type: .path, ops: o1),
            estimatedPoints: estimatedPoints
        )
    }

    static func _computeEllipsePoints(increment: Double, cx: Double, cy: Double, rx: Double, ry: Double, offset: Double, overlap: Double, o: inout ResolvedOptions) -> ([[Double]], [[Double]]) {
        let coreOnly = o.roughness == 0
        var corePoints: [[Double]] = []
        var allPoints: [[Double]] = []

        if coreOnly {
            let inc = increment / 4
            allPoints.append([cx + rx * cos(-inc), cy + ry * sin(-inc)])
            var angle: Double = 0
            while angle <= CircleConstants.fullCircle {
                let p = [cx + rx * cos(angle), cy + ry * sin(angle)]
                corePoints.append(p)
                allPoints.append(p)
                angle += inc
            }
            allPoints.append([cx + rx * cos(0), cy + ry * sin(0)])
            allPoints.append([cx + rx * cos(inc), cy + ry * sin(inc)])
        } else {
            let radOffset = _offsetOpt(x: 0.5, o: &o) - (Double.pi / 2)
            allPoints.append([
                _offsetOpt(x: offset, o: &o) + cx + 0.9 * rx * cos(radOffset - increment),
                _offsetOpt(x: offset, o: &o) + cy + 0.9 * ry * sin(radOffset - increment),
            ])
            let endAngle = CircleConstants.fullCircle + radOffset - ArcConstants.epsilon
            var angle = radOffset
            while angle < endAngle {
                let p = [
                    _offsetOpt(x: offset, o: &o) + cx + rx * cos(angle),
                    _offsetOpt(x: offset, o: &o) + cy + ry * sin(angle),
                ]
                corePoints.append(p)
                allPoints.append(p)
                angle += increment
            }
            allPoints.append([
                _offsetOpt(x: offset, o: &o) + cx + rx * cos(radOffset + CircleConstants.fullCircle + overlap * ArcConstants.overlapFactor),
                _offsetOpt(x: offset, o: &o) + cy + ry * sin(radOffset + CircleConstants.fullCircle + overlap * ArcConstants.overlapFactor),
            ])
            allPoints.append([
                _offsetOpt(x: offset, o: &o) + cx + 0.98 * rx * cos(radOffset + overlap),
                _offsetOpt(x: offset, o: &o) + cy + 0.98 * ry * sin(radOffset + overlap),
            ])
            allPoints.append([
                _offsetOpt(x: offset, o: &o) + cx + 0.9 * rx * cos(radOffset + overlap * 0.5),
                _offsetOpt(x: offset, o: &o) + cy + 0.9 * ry * sin(radOffset + overlap * 0.5),
            ])
        }

        return (allPoints, corePoints)
    }

    // MARK: - Arc

    static func arc(x: Double, y: Double, width: Double, height: Double, start: Double, stop: Double, closed: Bool, roughClosure: Bool, o: inout ResolvedOptions) -> OpSet {
        let cx = x
        let cy = y
        var rx = abs(width / 2)
        var ry = abs(height / 2)
        rx += _offsetOpt(x: rx * EllipseConstants.radiusOffsetMultiplier, o: &o)
        ry += _offsetOpt(x: ry * EllipseConstants.radiusOffsetMultiplier, o: &o)

        var strt = start
        var stp = stop
        while strt < 0 {
            strt += CircleConstants.fullCircle
            stp += CircleConstants.fullCircle
        }
        if (stp - strt) > (CircleConstants.fullCircle) {
            strt = 0
            stp = CircleConstants.fullCircle
        }

        let ellipseInc = CircleConstants.fullCircle / o.curveStepCount
        let arcInc = min(ellipseInc / 2, (stp - strt) / 2)
        var ops = _arcOps(increment: arcInc, cx: cx, cy: cy, rx: rx, ry: ry, strt: strt, stp: stp, offset: 1, o: &o)
        if !o.disableMultiStroke {
            let o2 = _arcOps(increment: arcInc, cx: cx, cy: cy, rx: rx, ry: ry, strt: strt, stp: stp, offset: 1.5, o: &o)
            ops.append(contentsOf: o2)
        }

        if closed {
            if roughClosure {
                ops.append(contentsOf: doubleLine(x1: cx, y1: cy, x2: cx + rx * cos(strt), y2: cy + ry * sin(strt), o: &o))
                ops.append(contentsOf: doubleLine(x1: cx, y1: cy, x2: cx + rx * cos(stp), y2: cy + ry * sin(stp), o: &o))
            } else {
                ops.append(Op(op: .lineTo, data: [cx, cy]))
                ops.append(Op(op: .lineTo, data: [cx + rx * cos(strt), cy + ry * sin(strt)]))
            }
        }

        return OpSet(type: .path, ops: ops)
    }

    static func _arcOps(increment: Double, cx: Double, cy: Double, rx: Double, ry: Double, strt: Double, stp: Double, offset: Double, o: inout ResolvedOptions) -> [Op] {
        let radOffset = strt + _offsetOpt(x: 0.1, o: &o)
        var points: [[Double]] = []
        points.append([
            _offsetOpt(x: offset, o: &o) + cx + 0.9 * rx * cos(radOffset - increment),
            _offsetOpt(x: offset, o: &o) + cy + 0.9 * ry * sin(radOffset - increment),
        ])
        var angle = radOffset
        while angle <= stp {
            points.append([
                _offsetOpt(x: offset, o: &o) + cx + rx * cos(angle),
                _offsetOpt(x: offset, o: &o) + cy + ry * sin(angle),
            ])
            angle += increment
        }
        points.append([cx + rx * cos(stp), cy + ry * sin(stp)])
        points.append([cx + rx * cos(stp), cy + ry * sin(stp)])
        return _curveOps(points: points, closePoint: nil, o: &o)
    }

    // MARK: - Solid fill

    static func solidFillPolygon(polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        var ops: [Op] = []
        for points in polygonList {
            if !points.isEmpty {
                let offset = o.maxRandomnessOffset
                let len = points.count
                if len > 2 {
                    ops.append(Op(op: .move, data: [
                        points[0].x + _offsetOpt(x: offset, o: &o),
                        points[0].y + _offsetOpt(x: offset, o: &o),
                    ]))
                    for i in 1..<len {
                        ops.append(Op(op: .lineTo, data: [
                            points[i].x + _offsetOpt(x: offset, o: &o),
                            points[i].y + _offsetOpt(x: offset, o: &o),
                        ]))
                    }
                }
            }
        }
        return OpSet(type: .fillPath, ops: ops)
    }

    // MARK: - Bezier

    static func _bezierTo(x1: Double, y1: Double, x2: Double, y2: Double, x: Double, y: Double, current: CGPoint, o: inout ResolvedOptions) -> [Op] {
        var ops: [Op] = []
        let ros = [o.maxRandomnessOffset, o.maxRandomnessOffset + 0.3]
        let iterations = o.disableMultiStroke ? 1 : 2
        let preserveVertices = o.preserveVertices
        for i in 0..<iterations {
            if i == 0 {
                ops.append(Op(op: .move, data: [current.x, current.y]))
            } else {
                ops.append(Op(op: .move, data: [
                    current.x + (preserveVertices ? 0 : _offsetOpt(x: ros[0], o: &o)),
                    current.y + (preserveVertices ? 0 : _offsetOpt(x: ros[0], o: &o)),
                ]))
            }
            let f: [Double] = preserveVertices ? [x, y] : [x + _offsetOpt(x: ros[i], o: &o), y + _offsetOpt(x: ros[i], o: &o)]
            ops.append(Op(op: .bcurveTo, data: [
                x1 + _offsetOpt(x: ros[i], o: &o), y1 + _offsetOpt(x: ros[i], o: &o),
                x2 + _offsetOpt(x: ros[i], o: &o), y2 + _offsetOpt(x: ros[i], o: &o),
                f[0], f[1],
            ]))
        }
        return ops
    }

    // MARK: - SVG path

    static func svgPath(path: String, o: inout ResolvedOptions) -> OpSet {
        let segments = normalize(absolutize(parsePath(path)))
        var ops: [Op] = []
        var first: CGPoint = .zero
        var current: CGPoint = .zero

        for seg in segments {
            switch seg.key {
            case "M":
                current = CGPoint(x: seg.data[0], y: seg.data[1])
                first = current
            case "L":
                ops.append(contentsOf: doubleLine(x1: current.x, y1: current.y, x2: seg.data[0], y2: seg.data[1], o: &o))
                current = CGPoint(x: seg.data[0], y: seg.data[1])
            case "C":
                let (x1, y1, x2, y2, x, y) = (seg.data[0], seg.data[1], seg.data[2], seg.data[3], seg.data[4], seg.data[5])
                ops.append(contentsOf: _bezierTo(x1: x1, y1: y1, x2: x2, y2: y2, x: x, y: y, current: current, o: &o))
                current = CGPoint(x: x, y: y)
            case "Z":
                ops.append(contentsOf: doubleLine(x1: current.x, y1: current.y, x2: first.x, y2: first.y, o: &o))
                current = first
            default:
                break
            }
        }
        return OpSet(type: .path, ops: ops)
    }

    // MARK: - Pattern fill helpers (public for filler system)

    static func randOffset(x: Double, o: inout ResolvedOptions) -> Double {
        return _offsetOpt(x: x, o: &o)
    }

    static func randOffsetWithRange(min: Double, max: Double, o: inout ResolvedOptions) -> Double {
        return _offset(min: min, max: max, o: &o)
    }

    static func doubleLineFillOps(x1: Double, y1: Double, x2: Double, y2: Double, o: inout ResolvedOptions) -> [Op] {
        return doubleLine(x1: x1, y1: y1, x2: x2, y2: y2, o: &o, filling: true)
    }

    // MARK: - Pattern fill arc

    static func patternFillArc(x: Double, y: Double, width: Double, height: Double, start: Double, stop: Double, o: inout ResolvedOptions) -> [[CGPoint]] {
        let cx = x
        let cy = y
        var rx = abs(width / 2)
        var ry = abs(height / 2)
        rx += _offsetOpt(x: rx * EllipseConstants.radiusOffsetMultiplier, o: &o)
        ry += _offsetOpt(x: ry * EllipseConstants.radiusOffsetMultiplier, o: &o)
        var strt = start
        var stp = stop
        while strt < 0 {
            strt += CircleConstants.fullCircle
            stp += CircleConstants.fullCircle
        }
        if (stp - strt) > (CircleConstants.fullCircle) {
            strt = 0
            stp = CircleConstants.fullCircle
        }
        let increment = (stp - strt) / o.curveStepCount
        var points: [CGPoint] = []
        var angle = strt
        while angle <= stp {
            points.append(CGPoint(x: cx + rx * cos(angle), y: cy + ry * sin(angle)))
            angle += increment
        }
        points.append(CGPoint(x: cx + rx * cos(stp), y: cy + ry * sin(stp)))
        points.append(CGPoint(x: cx, y: cy))
        return [points]
    }

    // MARK: - RenderHelper factory

    static func renderHelper() -> RenderHelper {
        return RenderHelper(
            randOffset: { x, o in randOffset(x: x, o: &o) },
            randOffsetWithRange: { min, max, o in randOffsetWithRange(min: min, max: max, o: &o) },
            ellipse: { x, y, w, h, o in ellipse(x: x, y: y, width: w, height: h, o: &o) },
            doubleLineOps: { x1, y1, x2, y2, o in doubleLineFillOps(x1: x1, y1: y1, x2: x2, y2: y2, o: &o) }
        )
    }

    // MARK: - Pattern fill dispatch

    static func patternFillPolygons(polygonList: [[CGPoint]], o: inout ResolvedOptions) -> OpSet {
        let helper = renderHelper()
        let filler = getFiller(o: o, helper: helper)
        return filler.fillPolygons(polygonList, o: &o)
    }

    // MARK: - Random helpers

    static func random(_ o: inout ResolvedOptions) -> Double {
        if o.randomizer == nil {
            o.randomizer = Random(seed: o.seed)
        }
        return o.randomizer!.next()
    }

    static func _offset(min: Double, max: Double, o: inout ResolvedOptions, roughnessGain: Double = 1) -> Double {
        return o.roughness * roughnessGain * ((random(&o) * (max - min)) + min)
    }

    static func _offsetOpt(x: Double, o: inout ResolvedOptions, roughnessGain: Double = 1) -> Double {
        return _offset(min: -x, max: x, o: &o, roughnessGain: roughnessGain)
    }

    static func cloneOptionsAlterSeed(_ ops: ResolvedOptions) -> ResolvedOptions {
        var result = ops
        result.randomizer = nil
        if ops.seed != 0 {
            result.seed = ops.seed + 1
        }
        return result
    }
}
