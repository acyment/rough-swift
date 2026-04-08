/// RoughSwift — Sketchy, hand-drawn graphics for iOS.
///
/// A native Swift port of [Rough.js](https://roughjs.com) using Core Graphics.
///
/// ## Quick Start
///
/// ```swift
/// import RoughSwift
///
/// let gen = RoughGenerator()
/// var opts = Options()
/// opts.seed = 42
/// opts.fill = "red"
/// opts.fillStyle = .hachure
///
/// let rect = gen.rectangle(x: 10, y: 10, width: 200, height: 150, options: opts)
/// CGContextRenderer.draw(rect, in: context)
/// ```
///
/// ## Key Types
///
/// - ``RoughGenerator``: Creates ``Drawable`` shapes with sketchy, hand-drawn appearance
/// - ``CGContextRenderer``: Renders drawables to a `CGContext`
/// - ``RoughRenderer``: Convenience class combining generation and rendering
/// - ``RoughView``: UIView subclass for UIKit integration (iOS only)
/// - ``RoughLayer``: CALayer subclass as an alternative to RoughView
/// - ``Options``: Drawing configuration (roughness, fill, stroke, seed, etc.)
/// - ``Drawable``: Serializable result of shape generation (`Codable`)
