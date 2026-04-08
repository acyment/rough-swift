import CoreGraphics
import ImageIO
import Foundation
import UniformTypeIdentifiers
import RoughSwift

// RoughSwift Demo — generates a PNG gallery of all shapes and fill styles.
// Run: cd DemoApp && swift run

let width = 800
let height = 1200

guard let ctx = CGContext(
    data: nil, width: width, height: height,
    bitsPerComponent: 8, bytesPerRow: width * 4,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    print("Failed to create CGContext")
    exit(1)
}

// White background
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

let renderer = RoughRenderer()
var opts = Options()
opts.seed = 42

// Row 1: Basic shapes (y=50..250)
print("Drawing basic shapes...")

opts.stroke = "#333"
opts.strokeWidth = 2
renderer.line(from: CGPoint(x: 30, y: 50), to: CGPoint(x: 170, y: 180), options: opts, in: ctx)

renderer.rectangle(CGRect(x: 210, y: 50, width: 150, height: 130), options: opts, in: ctx)

renderer.ellipse(center: CGPoint(x: 490, y: 115), width: 140, height: 100, options: opts, in: ctx)

renderer.circle(center: CGPoint(x: 670, y: 115), diameter: 120, options: opts, in: ctx)

// Row 2: Polygon, arc, curve, path (y=250..450)
print("Drawing polygon, arc, curve, path...")

let triangle: [CGPoint] = [
    CGPoint(x: 30, y: 430), CGPoint(x: 170, y: 430), CGPoint(x: 100, y: 280)
]
renderer.polygon(points: triangle, options: opts, in: ctx)

renderer.arc(center: CGPoint(x: 300, y: 350), width: 150, height: 150, start: 0, stop: .pi * 1.3, closed: true, options: opts, in: ctx)

let curvePts: [CGPoint] = [
    CGPoint(x: 410, y: 430), CGPoint(x: 460, y: 280), CGPoint(x: 530, y: 380), CGPoint(x: 580, y: 280)
]
renderer.curve(points: curvePts, options: opts, in: ctx)

renderer.path("M620,280 C650,430 720,280 770,430", options: opts, in: ctx)

// Row 3-5: All 7 fill styles on rectangles (y=480..1100)
print("Drawing fill styles...")

let fillStyles: [(FillStyle, String)] = [
    (.hachure, "hachure"), (.solid, "solid"), (.zigzag, "zigzag"),
    (.crossHatch, "cross-hatch"), (.dots, "dots"), (.dashed, "dashed"),
    (.zigzagLine, "zigzag-line"),
]

for (i, (style, _)) in fillStyles.enumerated() {
    let col = i % 4
    let row = i / 4
    let x = Double(30 + col * 190)
    let y = Double(500 + row * 220)

    var fillOpts = opts
    fillOpts.fill = "#4A90D9"
    fillOpts.fillStyle = style
    fillOpts.stroke = "#333"
    renderer.rectangle(CGRect(x: x, y: y, width: 150, height: 150), options: fillOpts, in: ctx)
}

// Save to PNG
print("Saving to demo_output.png...")

guard let image = ctx.makeImage() else {
    print("Failed to create image")
    exit(1)
}

let outputPath = "demo_output.png"
let url = URL(fileURLWithPath: outputPath)
guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    print("Failed to create image destination")
    exit(1)
}
CGImageDestinationAddImage(dest, image, nil)
if CGImageDestinationFinalize(dest) {
    print("✓ Demo image saved to DemoApp/\(outputPath)")
    print("  \(width)x\(height) PNG with all 9 shapes and 7 fill styles")
} else {
    print("Failed to save image")
    exit(1)
}
