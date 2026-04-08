import CoreGraphics

// MARK: - Enums

/// The fill pattern style used when filling shapes.
public enum FillStyle: String, Codable {
    /// Diagonal line hatching (default).
    case hachure = "hachure"
    /// Solid color fill.
    case solid = "solid"
    /// Zigzag pattern fill.
    case zigzag = "zigzag"
    /// Cross-hatch pattern (perpendicular hachure lines).
    case crossHatch = "cross-hatch"
    /// Dot pattern fill.
    case dots = "dots"
    /// Dashed line fill.
    case dashed = "dashed"
    /// Zigzag line pattern fill.
    case zigzagLine = "zigzag-line"
}

/// The type of drawing operation.
public enum OpType: String, Codable {
    case move = "move"
    case lineTo = "lineTo"
    case bcurveTo = "bcurveTo"
}

/// The type of operation set within a ``Drawable``.
public enum OpSetType: String, Codable {
    /// Stroke path.
    case path = "path"
    /// Solid fill path.
    case fillPath = "fillPath"
    /// Pattern fill sketch (hachure, dots, etc).
    case fillSketch = "fillSketch"
}

// MARK: - Data structures

/// A single drawing operation (move, line, or bezier curve).
public struct Op: Codable {
    public let op: OpType
    public var data: [Double]

    public init(op: OpType, data: [Double]) {
        self.op = op
        self.data = data
    }
}

/// A collection of drawing operations forming a stroke, fill, or fill pattern.
public struct OpSet: Codable {
    public var type: OpSetType
    public var ops: [Op]
    public var size: CGPoint?
    public var path: String?

    public init(type: OpSetType, ops: [Op], size: CGPoint? = nil, path: String? = nil) {
        self.type = type
        self.ops = ops
        self.size = size
        self.path = path
    }
}

/// The result of generating a rough shape. Contains all drawing operations needed to render the shape.
/// Drawables are value types and can be safely passed across threads or serialized via `Codable`.
public struct Drawable: Codable {
    public let shape: String
    public let options: ResolvedOptions
    public var sets: [OpSet]

    public init(shape: String, options: ResolvedOptions, sets: [OpSet]) {
        self.shape = shape
        self.options = options
        self.sets = sets
    }
}

/// SVG path representation of a drawing operation set, for serialization.
public struct PathInfo: Codable {
    public let d: String
    public let stroke: String
    public let strokeWidth: Double
    public let fill: String?

    public init(d: String, stroke: String, strokeWidth: Double, fill: String? = nil) {
        self.d = d
        self.stroke = stroke
        self.strokeWidth = strokeWidth
        self.fill = fill
    }
}

// MARK: - Options

/// User-facing drawing options. All properties are optional — unset values use defaults.
///
/// ```swift
/// var opts = Options()
/// opts.seed = 42
/// opts.roughness = 2
/// opts.fill = "red"
/// opts.fillStyle = .hachure
/// ```
public struct Options: Codable {
    public var maxRandomnessOffset: Double?
    public var roughness: Double?
    public var bowing: Double?
    public var stroke: String?
    public var strokeWidth: Double?
    public var curveFitting: Double?
    public var curveTightness: Double?
    public var curveStepCount: Double?
    public var fill: String?
    public var fillStyle: FillStyle?
    public var fillWeight: Double?
    public var hachureAngle: Double?
    public var hachureGap: Double?
    public var simplification: Double?
    public var dashOffset: Double?
    public var dashGap: Double?
    public var zigzagOffset: Double?
    public var seed: Int?
    public var strokeLineDash: [Double]?
    public var strokeLineDashOffset: Double?
    public var fillLineDash: [Double]?
    public var fillLineDashOffset: Double?
    public var disableMultiStroke: Bool?
    public var disableMultiStrokeFill: Bool?
    public var preserveVertices: Bool?
    public var fixedDecimalPlaceDigits: Int?
    public var fillShapeRoughnessGain: Double?

    public init() {}
}

public struct ResolvedOptions: Codable {
    private enum CodingKeys: String, CodingKey {
        case maxRandomnessOffset, roughness, bowing, stroke, strokeWidth
        case curveFitting, curveTightness, curveStepCount, fill, fillStyle
        case fillWeight, hachureAngle, hachureGap, simplification
        case dashOffset, dashGap, zigzagOffset, seed
        case strokeLineDash, strokeLineDashOffset, fillLineDash, fillLineDashOffset
        case disableMultiStroke, disableMultiStrokeFill, preserveVertices
        case fixedDecimalPlaceDigits, fillShapeRoughnessGain
        // randomizer intentionally excluded
    }

    public var maxRandomnessOffset: Double
    public var roughness: Double
    public var bowing: Double
    public var stroke: String
    public var strokeWidth: Double
    public var curveFitting: Double
    public var curveTightness: Double
    public var curveStepCount: Double
    public var fill: String?
    public var fillStyle: FillStyle
    public var fillWeight: Double
    public var hachureAngle: Double
    public var hachureGap: Double
    public var simplification: Double?
    public var dashOffset: Double
    public var dashGap: Double
    public var zigzagOffset: Double
    public var seed: Int
    public var strokeLineDash: [Double]?
    public var strokeLineDashOffset: Double?
    public var fillLineDash: [Double]?
    public var fillLineDashOffset: Double?
    public var disableMultiStroke: Bool
    public var disableMultiStrokeFill: Bool
    public var preserveVertices: Bool
    public var fixedDecimalPlaceDigits: Int?
    public var fillShapeRoughnessGain: Double
    var randomizer: Random?

    public static let defaults = ResolvedOptions(
        maxRandomnessOffset: 2,
        roughness: 1,
        bowing: 1,
        stroke: "#000",
        strokeWidth: 1,
        curveFitting: 0.95,
        curveTightness: 0,
        curveStepCount: 9,
        fillStyle: .hachure,
        fillWeight: -1,
        hachureAngle: -41,
        hachureGap: -1,
        dashOffset: -1,
        dashGap: -1,
        zigzagOffset: -1,
        seed: 0,
        disableMultiStroke: false,
        disableMultiStrokeFill: false,
        preserveVertices: false,
        fillShapeRoughnessGain: 0.8
    )
}
