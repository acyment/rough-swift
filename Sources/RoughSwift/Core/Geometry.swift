import CoreGraphics

typealias Line = (CGPoint, CGPoint)

func lineLength(_ line: Line) -> Double {
    return hypot(line.0.x - line.1.x, line.0.y - line.1.y)
}

/// Normalizes a line to ensure p1 has the smaller x-coordinate.
/// This ensures consistent line processing regardless of point order.
/// - Parameter line: The input line tuple
/// - Returns: A normalized line with p1.x <= p2.x
func normalizeLine(_ line: Line) -> Line {
    if line.0.x > line.1.x {
        return (line.1, line.0)
    }
    return line
}

// MARK: - Geometric Constants

/// Circle/ellipse related constants
enum CircleConstants {
    /// Full circle in radians (2π)
    static let fullCircle: Double = Double.pi * 2
}

// MARK: - Line Rendering Constants

/// Thresholds for line roughness calculation
enum LineThresholds {
    /// Short line threshold - lines shorter than this get full roughness
    static let short: Double = 200
    
    /// Long line threshold - lines longer than this get minimum roughness
    static let long: Double = 500
    
    /// Roughness gain calculation for medium-length lines
    /// Returns roughness gain based on line length using linear interpolation
    static func roughnessGain(forLength length: Double) -> Double {
        if length < short {
            return 1.0
        } else if length > long {
            return 0.4
        } else {
            // Linear interpolation: (-0.0016668) * length + 1.233334
            return -0.0016668 * length + 1.233334
        }
    }
}

/// Diverge point calculation constants
enum DivergePoint {
    /// Base value for diverge point calculation
    static let base: Double = 0.2
    
    /// Random variation range added to base
    static let variation: Double = 0.2
}

/// Ellipse parameter calculation constants
enum EllipseConstants {
    /// Curve fitting randomness factor
    static let curveFitRandomnessFactor: Double = 1.0
    
    /// Perimeter scaling factor
    static let perimeterScale: Double = 200
    
    /// Offset multiplier for ellipse radii
    static let radiusOffsetMultiplier: Double = 0.01
}

/// Arc calculation constants
enum ArcConstants {
    /// Small epsilon value for angle comparisons
    static let epsilon: Double = 0.01
    
    /// Overlap factor for ellipse point computation
    static let overlapFactor: Double = 0.5
}

// MARK: - Fill Pattern Constants

/// Zigzag pattern constants
enum ZigzagConstants {
    /// Multiplier for gap calculation
    static let gapMultiplier: Double = 0.5
    
    /// Default hachure gap multiplier when not specified
    static let defaultGapMultiplier: Double = 4.0
}

/// Dashed pattern constants
enum DashedConstants {
    /// Default gap multiplier for dash calculations
    static let defaultGapMultiplier: Double = 4.0
}

/// Dot pattern constants
enum DotConstants {
    /// Random offset divisor for dot placement
    static let randomOffsetDivisor: Double = 4.0
    
    /// Default gap multiplier
    static let defaultGapMultiplier: Double = 4.0
}
