import CoreGraphics

/// High-level convenience class that combines ``RoughGenerator`` and ``CGContextRenderer``.
///
/// Each method generates a shape and immediately renders it to the provided `CGContext`.
///
/// ```swift
/// let renderer = RoughRenderer()
/// var opts = Options()
/// opts.seed = 42
/// opts.fill = "blue"
/// renderer.rectangle(CGRect(x: 10, y: 10, width: 100, height: 80), options: opts, in: context)
/// ```
public class RoughRenderer {
    public let generator: RoughGenerator

    public init(options: Options? = nil) {
        self.generator = RoughGenerator(options: options)
    }

    public func draw(_ drawable: Drawable, in context: CGContext) {
        CGContextRenderer.draw(drawable, in: context)
    }

    // MARK: - Convenience shape methods (generate + draw)

    @discardableResult
    public func line(from p1: CGPoint, to p2: CGPoint, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.line(x1: p1.x, y1: p1.y, x2: p2.x, y2: p2.y, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func rectangle(_ rect: CGRect, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.rectangle(x: rect.origin.x, y: rect.origin.y, width: rect.width, height: rect.height, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func ellipse(center: CGPoint, width: Double, height: Double, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.ellipse(x: center.x, y: center.y, width: width, height: height, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func circle(center: CGPoint, diameter: Double, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.circle(x: center.x, y: center.y, diameter: diameter, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func linearPath(points: [CGPoint], options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.linearPath(points: points, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func polygon(points: [CGPoint], options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.polygon(points: points, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func arc(center: CGPoint, width: Double, height: Double, start: Double, stop: Double, closed: Bool = false, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.arc(x: center.x, y: center.y, width: width, height: height, start: start, stop: stop, closed: closed, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func curve(points: [CGPoint], options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.curve(points: points, options: options)
        draw(d, in: context)
        return d
    }

    @discardableResult
    public func path(_ svgPath: String, options: Options? = nil, in context: CGContext) -> Drawable {
        let d = generator.path(d: svgPath, options: options)
        draw(d, in: context)
        return d
    }
}
