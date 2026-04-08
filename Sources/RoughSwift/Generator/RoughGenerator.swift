import CoreGraphics

private let NOS = "none"

/// Generates hand-drawn, sketchy shapes as ``Drawable`` objects.
///
/// `RoughGenerator` is the core API for creating rough shapes. It produces ``Drawable`` values
/// that can be rendered to a `CGContext` via ``CGContextRenderer`` or ``RoughRenderer``.
///
/// ```swift
/// let gen = RoughGenerator()
/// var opts = Options()
/// opts.seed = 42
/// opts.fill = "red"
/// let rect = gen.rectangle(x: 10, y: 10, width: 100, height: 80, options: opts)
/// CGContextRenderer.draw(rect, in: context)
/// ```
///
/// - Note: `RoughGenerator` is **not** thread-safe due to mutable PRNG state.
///   Create separate instances for concurrent use.
public class RoughGenerator {
    public var defaultOptions: ResolvedOptions = .defaults

    public init(options: Options? = nil) {
        if let opts = options {
            defaultOptions = resolveOptions(opts)
        }
    }

    public static func newSeed() -> Int {
        return randomSeed()
    }

    public func resolveOptions(_ options: Options?) -> ResolvedOptions {
        guard let options = options else { return defaultOptions }
        var o = defaultOptions
        
        // Property mappings: (source getter, destination setter)
        typealias PropertyMapping = () -> Void
        let mappings: [PropertyMapping] = [
            { if let v = options.maxRandomnessOffset { o.maxRandomnessOffset = v } },
            { if let v = options.roughness { o.roughness = v } },
            { if let v = options.bowing { o.bowing = v } },
            { if let v = options.stroke { o.stroke = v } },
            { if let v = options.strokeWidth { o.strokeWidth = v } },
            { if let v = options.curveFitting { o.curveFitting = v } },
            { if let v = options.curveTightness { o.curveTightness = v } },
            { if let v = options.curveStepCount { o.curveStepCount = v } },
            { if let v = options.fill { o.fill = v } },
            { if let v = options.fillStyle { o.fillStyle = v } },
            { if let v = options.fillWeight { o.fillWeight = v } },
            { if let v = options.hachureAngle { o.hachureAngle = v } },
            { if let v = options.hachureGap { o.hachureGap = v } },
            { if let v = options.simplification { o.simplification = v } },
            { if let v = options.dashOffset { o.dashOffset = v } },
            { if let v = options.dashGap { o.dashGap = v } },
            { if let v = options.zigzagOffset { o.zigzagOffset = v } },
            { if let v = options.seed { o.seed = v } },
            { if let v = options.strokeLineDash { o.strokeLineDash = v } },
            { if let v = options.strokeLineDashOffset { o.strokeLineDashOffset = v } },
            { if let v = options.fillLineDash { o.fillLineDash = v } },
            { if let v = options.fillLineDashOffset { o.fillLineDashOffset = v } },
            { if let v = options.disableMultiStroke { o.disableMultiStroke = v } },
            { if let v = options.disableMultiStrokeFill { o.disableMultiStrokeFill = v } },
            { if let v = options.preserveVertices { o.preserveVertices = v } },
            { if let v = options.fixedDecimalPlaceDigits { o.fixedDecimalPlaceDigits = v } },
            { if let v = options.fillShapeRoughnessGain { o.fillShapeRoughnessGain = v } },
        ]
        
        // Apply all mappings
        for mapping in mappings {
            mapping()
        }
        
        o.randomizer = nil
        return o
    }

    private func _d(_ shape: String, _ sets: [OpSet], _ options: ResolvedOptions) -> Drawable {
        return Drawable(shape: shape, options: options, sets: sets)
    }

    // MARK: - Shape methods

    public func line(x1: Double, y1: Double, x2: Double, y2: Double, options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        return _d("line", [Renderer.line(x1: x1, y1: y1, x2: x2, y2: y2, o: &o)], o)
    }

    public func rectangle(x: Double, y: Double, width: Double, height: Double, options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        let outline = Renderer.rectangle(x: x, y: y, width: width, height: height, o: &o)

        if let fill = o.fill, fill != "transparent", fill != NOS {
            let points: [CGPoint] = [
                CGPoint(x: x, y: y), CGPoint(x: x + width, y: y),
                CGPoint(x: x + width, y: y + height), CGPoint(x: x, y: y + height),
            ]
            if o.fillStyle == .solid {
                paths.append(Renderer.solidFillPolygon(polygonList: [points], o: &o))
            } else {
                paths.append(Renderer.patternFillPolygons(polygonList: [points], o: &o))
            }
        }
        if o.stroke != NOS {
            paths.append(outline)
        }
        return _d("rectangle", paths, o)
    }

    public func ellipse(x: Double, y: Double, width: Double, height: Double, options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        let ellipseParams = Renderer.generateEllipseParams(width: width, height: height, o: &o)
        let ellipseResponse = Renderer.ellipseWithParams(x: x, y: y, o: &o, ellipseParams: ellipseParams)

        if let fill = o.fill, fill != "transparent", fill != NOS {
            if o.fillStyle == .solid {
                var shape = Renderer.ellipseWithParams(x: x, y: y, o: &o, ellipseParams: ellipseParams).opset
                shape.type = .fillPath
                paths.append(shape)
            } else {
                let pts = ellipseResponse.estimatedPoints
                paths.append(Renderer.patternFillPolygons(polygonList: [pts], o: &o))
            }
        }
        if o.stroke != NOS {
            paths.append(ellipseResponse.opset)
        }
        return _d("ellipse", paths, o)
    }

    public func circle(x: Double, y: Double, diameter: Double, options: Options? = nil) -> Drawable {
        var d = ellipse(x: x, y: y, width: diameter, height: diameter, options: options)
        d = Drawable(shape: "circle", options: d.options, sets: d.sets)
        return d
    }

    public func linearPath(points: [CGPoint], options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        return _d("linearPath", [Renderer.linearPath(points: points, close: false, o: &o)], o)
    }

    public func polygon(points: [CGPoint], options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        let outline = Renderer.linearPath(points: points, close: true, o: &o)

        if let fill = o.fill, fill != "transparent", fill != NOS {
            if o.fillStyle == .solid {
                paths.append(Renderer.solidFillPolygon(polygonList: [points], o: &o))
            } else {
                paths.append(Renderer.patternFillPolygons(polygonList: [points], o: &o))
            }
        }
        if o.stroke != NOS {
            paths.append(outline)
        }
        return _d("polygon", paths, o)
    }

    public func arc(x: Double, y: Double, width: Double, height: Double, start: Double, stop: Double, closed: Bool = false, options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        let outline = Renderer.arc(x: x, y: y, width: width, height: height, start: start, stop: stop, closed: closed, roughClosure: true, o: &o)

        if closed, let fill = o.fill, fill != "transparent", fill != NOS {
            if o.fillStyle == .solid {
                var fillOptions = o
                fillOptions.disableMultiStroke = true
                var shape = Renderer.arc(x: x, y: y, width: width, height: height, start: start, stop: stop, closed: true, roughClosure: false, o: &fillOptions)
                shape.type = .fillPath
                paths.append(shape)
            } else {
                let arcPoints = Renderer.patternFillArc(x: x, y: y, width: width, height: height, start: start, stop: stop, o: &o)
                paths.append(Renderer.patternFillPolygons(polygonList: arcPoints, o: &o))
            }
        }
        if o.stroke != NOS {
            paths.append(outline)
        }
        return _d("arc", paths, o)
    }

    public func curve(points: [CGPoint], options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        let outline = Renderer.curve(points: points, o: &o)

        if let fill = o.fill, fill != NOS, fill != "transparent" {
            if o.fillStyle == .solid {
                var fillO = o
                fillO.disableMultiStroke = true
                fillO.roughness = o.roughness > 0 ? o.roughness + o.fillShapeRoughnessGain : 0
                let fillShape = Renderer.curve(points: points, o: &fillO)
                paths.append(OpSet(type: .fillPath, ops: _mergedShape(fillShape.ops)))
            } else {
                var polyPoints: [CGPoint] = []
                if points.count < 3 {
                    polyPoints.append(contentsOf: points)
                } else if points.count == 3 {
                    let bezPts = curveToBezier([points[0], points[0], points[1], points[2]])
                    polyPoints.append(contentsOf: pointsOnBezierCurves(bezPts, tolerance: 10, distance: (1 + o.roughness) / 2))
                } else {
                    let bezPts = curveToBezier(points)
                    polyPoints.append(contentsOf: pointsOnBezierCurves(bezPts, tolerance: 10, distance: (1 + o.roughness) / 2))
                }
                if !polyPoints.isEmpty {
                    paths.append(Renderer.patternFillPolygons(polygonList: [polyPoints], o: &o))
                }
            }
        }
        if o.stroke != NOS {
            paths.append(outline)
        }
        return _d("curve", paths, o)
    }

    public func path(d: String, options: Options? = nil) -> Drawable {
        var o = resolveOptions(options)
        var paths: [OpSet] = []
        if d.isEmpty {
            return _d("path", paths, o)
        }

        let cleaned = d.replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "- ", with: "-")
            .replacingOccurrences(of: "  ", with: " ")

        let hasFill = o.fill != nil && o.fill != "transparent" && o.fill != NOS
        let hasStroke = o.stroke != NOS
        let simplified = (o.simplification != nil) && (o.simplification! < 1)
        let distance = simplified ? (4 - 4 * (o.simplification ?? 1)) : ((1 + o.roughness) / 2)
        let sets = pointsOnPath(cleaned, tolerance: 1, distance: distance)
        let shape = Renderer.svgPath(path: cleaned, o: &o)

        if hasFill {
            if o.fillStyle == .solid {
                if sets.count == 1 {
                    var fillO = o
                    fillO.disableMultiStroke = true
                    fillO.roughness = o.roughness > 0 ? o.roughness + o.fillShapeRoughnessGain : 0
                    let fillShape = Renderer.svgPath(path: cleaned, o: &fillO)
                    paths.append(OpSet(type: .fillPath, ops: _mergedShape(fillShape.ops)))
                } else {
                    paths.append(Renderer.solidFillPolygon(polygonList: sets, o: &o))
                }
            } else {
                paths.append(Renderer.patternFillPolygons(polygonList: sets, o: &o))
            }
        }
        if hasStroke {
            if simplified {
                for set in sets {
                    paths.append(Renderer.linearPath(points: set, close: false, o: &o))
                }
            } else {
                paths.append(shape)
            }
        }

        return _d("path", paths, o)
    }

    // MARK: - Serialization

    public func opsToPath(_ drawing: OpSet, fixedDecimals: Int? = nil) -> String {
        var path = ""
        for item in drawing.ops {
            let data: [Double]
            if let fd = fixedDecimals, fd >= 0 {
                data = item.data.map { Double(String(format: "%.\(fd)f", $0))! }
            } else {
                data = item.data
            }
            switch item.op {
            case .move:
                path += "M\(data[0]) \(data[1]) "
            case .bcurveTo:
                path += "C\(data[0]) \(data[1]), \(data[2]) \(data[3]), \(data[4]) \(data[5]) "
            case .lineTo:
                path += "L\(data[0]) \(data[1]) "
            }
        }
        return path.trimmingCharacters(in: .whitespaces)
    }

    public func toPaths(_ drawable: Drawable) -> [PathInfo] {
        let sets = drawable.sets
        let o = drawable.options
        var paths: [PathInfo] = []
        for drawing in sets {
            switch drawing.type {
            case .path:
                paths.append(PathInfo(
                    d: opsToPath(drawing),
                    stroke: o.stroke,
                    strokeWidth: o.strokeWidth,
                    fill: NOS
                ))
            case .fillPath:
                paths.append(PathInfo(
                    d: opsToPath(drawing),
                    stroke: NOS,
                    strokeWidth: 0,
                    fill: o.fill ?? NOS
                ))
            case .fillSketch:
                paths.append(fillSketch(drawing, o: o))
            }
        }
        return paths
    }

    private func fillSketch(_ drawing: OpSet, o: ResolvedOptions) -> PathInfo {
        var fweight = o.fillWeight
        if fweight < 0 {
            fweight = o.strokeWidth / 2
        }
        return PathInfo(
            d: opsToPath(drawing),
            stroke: o.fill ?? NOS,
            strokeWidth: fweight,
            fill: NOS
        )
    }

    private func _mergedShape(_ input: [Op]) -> [Op] {
        return input.enumerated().filter { i, op in
            if i == 0 { return true }
            return op.op != .move
        }.map { $0.element }
    }
}
