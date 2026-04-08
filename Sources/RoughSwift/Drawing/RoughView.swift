#if canImport(UIKit)
import UIKit

/// A `UIView` subclass that renders rough, hand-drawn shapes.
///
/// Add drawables via convenience methods or directly to the ``drawables`` array.
/// The view has a transparent background by default and redraws automatically when drawables change.
///
/// ```swift
/// let roughView = RoughView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
/// var opts = Options()
/// opts.seed = 42
/// opts.fill = "red"
/// roughView.rectangle(CGRect(x: 10, y: 10, width: 200, height: 150), options: opts)
/// view.addSubview(roughView)
/// ```
public class RoughView: UIView {
    public let generator = RoughGenerator()
    public var drawables: [Drawable] = [] {
        didSet { setNeedsDisplay() }
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    public override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        for drawable in drawables {
            CGContextRenderer.draw(drawable, in: context)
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
#endif
