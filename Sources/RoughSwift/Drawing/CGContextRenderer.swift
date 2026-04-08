import Foundation
import CoreGraphics

/// Renders ``Drawable`` shapes to a `CGContext`.
///
/// Maps drawing operations (move, lineTo, bezierCurveTo) to Core Graphics calls.
/// Handles stroke, solid fill, and pattern fill rendering with proper state isolation.
public enum CGContextRenderer {

    public static func draw(_ drawable: Drawable, in ctx: CGContext) {
        let sets = drawable.sets
        let o = drawable.options
        let precision = o.fixedDecimalPlaceDigits

        for drawing in sets {
            switch drawing.type {
            case .path:
                ctx.saveGState()
                ctx.setStrokeColor(parseColor(o.stroke == "none" ? "transparent" : o.stroke))
                ctx.setLineWidth(CGFloat(o.strokeWidth))
                if let dash = o.strokeLineDash {
                    ctx.setLineDash(phase: CGFloat(o.strokeLineDashOffset ?? 0),
                                    lengths: dash.map { CGFloat($0) })
                }
                drawOps(ctx, drawing, precision: precision, stroke: true)
                ctx.restoreGState()

            case .fillPath:
                ctx.saveGState()
                ctx.setFillColor(parseColor(o.fill ?? ""))
                let fillRule: CGPathFillRule = (drawable.shape == "curve" || drawable.shape == "polygon" || drawable.shape == "path") ? .evenOdd : .winding
                drawOps(ctx, drawing, precision: precision, stroke: false, fillRule: fillRule)
                ctx.restoreGState()

            case .fillSketch:
                ctx.saveGState()
                var fweight = o.fillWeight
                if fweight < 0 { fweight = o.strokeWidth / 2 }
                if let dash = o.fillLineDash {
                    ctx.setLineDash(phase: CGFloat(o.fillLineDashOffset ?? 0),
                                    lengths: dash.map { CGFloat($0) })
                }
                ctx.setStrokeColor(parseColor(o.fill ?? ""))
                ctx.setLineWidth(CGFloat(fweight))
                drawOps(ctx, drawing, precision: precision, stroke: true)
                ctx.restoreGState()
            }
        }
    }

    private static func drawOps(_ ctx: CGContext, _ drawing: OpSet, precision: Int?, stroke: Bool, fillRule: CGPathFillRule = .winding) {
        ctx.beginPath()
        for item in drawing.ops {
            let data: [Double]
            if let p = precision, p >= 0 {
                data = item.data.map { Double(String(format: "%.\(p)f", $0))! }
            } else {
                data = item.data
            }
            switch item.op {
            case .move:
                ctx.move(to: CGPoint(x: data[0], y: data[1]))
            case .bcurveTo:
                ctx.addCurve(to: CGPoint(x: data[4], y: data[5]),
                             control1: CGPoint(x: data[0], y: data[1]),
                             control2: CGPoint(x: data[2], y: data[3]))
            case .lineTo:
                ctx.addLine(to: CGPoint(x: data[0], y: data[1]))
            }
        }
        if stroke {
            ctx.strokePath()
        } else {
            ctx.fillPath(using: fillRule)
        }
    }

    // MARK: - Color parsing

    private static func parseColor(_ color: String) -> CGColor {
        if color == "transparent" || color.isEmpty {
            return CGColor(red: 0, green: 0, blue: 0, alpha: 0)
        }
        if color.hasPrefix("#") {
            return hexToColor(color)
        }
        // Named colors - basic set
        switch color.lowercased() {
        case "black": return CGColor(red: 0, green: 0, blue: 0, alpha: 1)
        case "white": return CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        case "red": return CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        case "green": return CGColor(red: 0, green: 0.502, blue: 0, alpha: 1)
        case "blue": return CGColor(red: 0, green: 0, blue: 1, alpha: 1)
        case "yellow": return CGColor(red: 1, green: 1, blue: 0, alpha: 1)
        case "orange": return CGColor(red: 1, green: 0.647, blue: 0, alpha: 1)
        case "gray", "grey": return CGColor(red: 0.502, green: 0.502, blue: 0.502, alpha: 1)
        case "none": return CGColor(red: 0, green: 0, blue: 0, alpha: 0)
        default: return CGColor(red: 0, green: 0, blue: 0, alpha: 1)
        }
    }

    private static func hexToColor(_ hex: String) -> CGColor {
        var hexStr = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hexStr.hasPrefix("#") { hexStr.removeFirst() }

        var r: Double = 0, g: Double = 0, b: Double = 0, a: Double = 1

        switch hexStr.count {
        case 3:
            let chars = Array(hexStr)
            r = Double(Int(String(chars[0]) + String(chars[0]), radix: 16) ?? 0) / 255
            g = Double(Int(String(chars[1]) + String(chars[1]), radix: 16) ?? 0) / 255
            b = Double(Int(String(chars[2]) + String(chars[2]), radix: 16) ?? 0) / 255
        case 6:
            let scanner = Scanner(string: hexStr)
            var hexNum: UInt64 = 0
            scanner.scanHexInt64(&hexNum)
            r = Double((hexNum >> 16) & 0xFF) / 255
            g = Double((hexNum >> 8) & 0xFF) / 255
            b = Double(hexNum & 0xFF) / 255
        case 8:
            let scanner = Scanner(string: hexStr)
            var hexNum: UInt64 = 0
            scanner.scanHexInt64(&hexNum)
            r = Double((hexNum >> 24) & 0xFF) / 255
            g = Double((hexNum >> 16) & 0xFF) / 255
            b = Double((hexNum >> 8) & 0xFF) / 255
            a = Double(hexNum & 0xFF) / 255
        default:
            break
        }

        return CGColor(red: r, green: g, blue: b, alpha: a)
    }
}
