import QuartzCore
import CoreGraphics

/// A `CALayer` subclass that renders rough, hand-drawn shapes.
///
/// Add drawables via convenience methods or directly to the ``drawables`` array.
/// The layer automatically redraws when drawables change.
public class RoughLayer: CALayer {
    public let generator = RoughGenerator()
    public var drawables: [Drawable] = [] {
        didSet { setNeedsDisplay() }
    }

    public override func draw(in ctx: CGContext) {
        for drawable in drawables {
            CGContextRenderer.draw(drawable, in: ctx)
        }
    }

    public func clear() {
        drawables = []
    }

    // MARK: - Convenience methods

    @discardableResult
    public func line(from p1: CGPoint, to p2: CGPoint, options: Options? = nil) -> Drawable {
        let d = generator.line(x1: p1.x, y1: p1.y, x2: p2.x, y2: p2.y, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func rectangle(_ rect: CGRect, options: Options? = nil) -> Drawable {
        let d = generator.rectangle(x: rect.origin.x, y: rect.origin.y, width: rect.width, height: rect.height, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func ellipse(center: CGPoint, width: Double, height: Double, options: Options? = nil) -> Drawable {
        let d = generator.ellipse(x: center.x, y: center.y, width: width, height: height, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func circle(center: CGPoint, diameter: Double, options: Options? = nil) -> Drawable {
        let d = generator.circle(x: center.x, y: center.y, diameter: diameter, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func polygon(points: [CGPoint], options: Options? = nil) -> Drawable {
        let d = generator.polygon(points: points, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func arc(center: CGPoint, width: Double, height: Double, start: Double, stop: Double, closed: Bool = false, options: Options? = nil) -> Drawable {
        let d = generator.arc(x: center.x, y: center.y, width: width, height: height, start: start, stop: stop, closed: closed, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func curve(points: [CGPoint], options: Options? = nil) -> Drawable {
        let d = generator.curve(points: points, options: options)
        drawables.append(d)
        return d
    }

    @discardableResult
    public func path(_ svgPath: String, options: Options? = nil) -> Drawable {
        let d = generator.path(d: svgPath, options: options)
        drawables.append(d)
        return d
    }
}
