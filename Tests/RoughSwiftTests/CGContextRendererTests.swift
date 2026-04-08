import XCTest
import CoreGraphics
@testable import RoughSwift

final class CGContextRendererTests: XCTestCase {

    private func makeBitmapContext(width: Int = 200, height: Int = 200) -> CGContext {
        return CGContext(
            data: nil,
            width: width, height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
    }

    // MARK: - CGContextRenderer.draw

    func testDrawLineDoesNotCrash() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let drawable = gen.line(x1: 10, y1: 10, x2: 100, y2: 100, options: opts)
        // Should not crash
        CGContextRenderer.draw(drawable, in: ctx)
    }

    func testDrawRectangleWithFill() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        let drawable = gen.rectangle(x: 10, y: 10, width: 80, height: 60, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)
    }

    func testDrawRectangleSolidFill() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "blue"
        opts.fillStyle = .solid
        let drawable = gen.rectangle(x: 10, y: 10, width: 80, height: 60, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)
    }

    func testDrawEllipse() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let drawable = gen.ellipse(x: 100, y: 100, width: 80, height: 60, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)
    }

    func testDrawWithLineDash() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.strokeLineDash = [5, 3]
        opts.strokeLineDashOffset = 2
        let drawable = gen.line(x1: 10, y1: 10, x2: 100, y2: 100, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)
    }

    func testDrawFillSketchWithFillLineDash() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "green"
        opts.fillLineDash = [4, 2]
        let drawable = gen.rectangle(x: 10, y: 10, width: 80, height: 60, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)
    }

    // MARK: - RoughRenderer convenience

    func testRoughRendererLine() {
        let ctx = makeBitmapContext()
        let renderer = RoughRenderer()
        var opts = Options()
        opts.seed = 42
        let d = renderer.line(from: CGPoint(x: 10, y: 10), to: CGPoint(x: 100, y: 100), options: opts, in: ctx)
        XCTAssertEqual(d.shape, "line")
    }

    func testRoughRendererRectangle() {
        let ctx = makeBitmapContext()
        let renderer = RoughRenderer()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        let d = renderer.rectangle(CGRect(x: 10, y: 10, width: 80, height: 60), options: opts, in: ctx)
        XCTAssertEqual(d.shape, "rectangle")
    }

    func testRoughRendererAllShapes() {
        let ctx = makeBitmapContext()
        let renderer = RoughRenderer()
        var opts = Options()
        opts.seed = 42

        let _ = renderer.line(from: .init(x: 0, y: 0), to: .init(x: 100, y: 100), options: opts, in: ctx)
        let _ = renderer.rectangle(CGRect(x: 10, y: 10, width: 80, height: 60), options: opts, in: ctx)
        let _ = renderer.ellipse(center: .init(x: 50, y: 50), width: 80, height: 60, options: opts, in: ctx)
        let _ = renderer.circle(center: .init(x: 50, y: 50), diameter: 80, options: opts, in: ctx)
        let _ = renderer.polygon(points: [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)], options: opts, in: ctx)
        let _ = renderer.arc(center: .init(x: 50, y: 50), width: 80, height: 80, start: 0, stop: .pi, options: opts, in: ctx)
        let _ = renderer.curve(points: [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)], options: opts, in: ctx)
        let _ = renderer.path("M10,10 L100,100", options: opts, in: ctx)
    }

    func testRoughRendererGeneratorAccessible() {
        let renderer = RoughRenderer()
        XCTAssertEqual(renderer.generator.defaultOptions.roughness, 1)
    }

    // MARK: - Draw produces non-blank image

    func testDrawProducesNonBlankPixels() {
        let ctx = makeBitmapContext()
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.stroke = "#000"
        let drawable = gen.line(x1: 10, y1: 10, x2: 190, y2: 190, options: opts)
        CGContextRenderer.draw(drawable, in: ctx)

        // Check that at least some pixels are non-zero (non-blank)
        guard let data = ctx.data else {
            XCTFail("No bitmap data")
            return
        }
        let pixelCount = 200 * 200
        let buffer = data.bindMemory(to: UInt8.self, capacity: pixelCount * 4)
        var nonZeroCount = 0
        for i in 0..<pixelCount {
            let alpha = buffer[i * 4 + 3]
            if alpha > 0 { nonZeroCount += 1 }
        }
        XCTAssertGreaterThan(nonZeroCount, 0, "Drawing should produce non-blank pixels")
    }
}
