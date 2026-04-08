import XCTest
import CoreGraphics
@testable import RoughSwift

/// Snapshot tests: render shapes to bitmap CGContext and verify pixel output.
/// Uses seeded determinism to ensure identical rendering across runs.
final class SnapshotTests: XCTestCase {

    private func makeBitmapContext(width: Int = 200, height: Int = 200) -> CGContext {
        CGContext(
            data: nil, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
    }

    private func pixelChecksum(_ ctx: CGContext) -> UInt64 {
        guard let data = ctx.data else { return 0 }
        let count = ctx.width * ctx.height * 4
        let buffer = data.bindMemory(to: UInt8.self, capacity: count)
        var hash: UInt64 = 5381
        for i in 0..<count {
            hash = ((hash &<< 5) &+ hash) &+ UInt64(buffer[i]) // djb2
        }
        return hash
    }

    private func nonZeroPixelCount(_ ctx: CGContext) -> Int {
        guard let data = ctx.data else { return 0 }
        let pixelCount = ctx.width * ctx.height
        let buffer = data.bindMemory(to: UInt8.self, capacity: pixelCount * 4)
        var count = 0
        for i in 0..<pixelCount {
            if buffer[i * 4 + 3] > 0 { count += 1 }
        }
        return count
    }

    private let gen = RoughGenerator()

    // MARK: - Non-blank rendering

    func testLineRendersPixels() {
        let ctx = makeBitmapContext()
        var opts = Options(); opts.seed = 42
        let d = gen.line(x1: 10, y1: 10, x2: 190, y2: 190, options: opts)
        CGContextRenderer.draw(d, in: ctx)
        XCTAssertGreaterThan(nonZeroPixelCount(ctx), 50, "Line should render visible pixels")
    }

    func testRectangleRendersPixels() {
        let ctx = makeBitmapContext()
        var opts = Options(); opts.seed = 42
        let d = gen.rectangle(x: 20, y: 20, width: 160, height: 120, options: opts)
        CGContextRenderer.draw(d, in: ctx)
        XCTAssertGreaterThan(nonZeroPixelCount(ctx), 100, "Rectangle should render visible pixels")
    }

    func testFilledRectangleRendersMorePixels() {
        let ctx1 = makeBitmapContext()
        var opts1 = Options(); opts1.seed = 42
        let d1 = gen.rectangle(x: 20, y: 20, width: 160, height: 120, options: opts1)
        CGContextRenderer.draw(d1, in: ctx1)

        let ctx2 = makeBitmapContext()
        var opts2 = Options(); opts2.seed = 42; opts2.fill = "red"
        let d2 = gen.rectangle(x: 20, y: 20, width: 160, height: 120, options: opts2)
        CGContextRenderer.draw(d2, in: ctx2)

        XCTAssertGreaterThan(nonZeroPixelCount(ctx2), nonZeroPixelCount(ctx1), "Filled rect should have more pixels")
    }

    func testEllipseRendersPixels() {
        let ctx = makeBitmapContext()
        var opts = Options(); opts.seed = 42
        let d = gen.ellipse(x: 100, y: 100, width: 150, height: 100, options: opts)
        CGContextRenderer.draw(d, in: ctx)
        XCTAssertGreaterThan(nonZeroPixelCount(ctx), 100)
    }

    func testSolidFillRendersPixels() {
        let ctx = makeBitmapContext()
        var opts = Options(); opts.seed = 42; opts.fill = "blue"; opts.fillStyle = .solid
        let d = gen.rectangle(x: 20, y: 20, width: 160, height: 120, options: opts)
        CGContextRenderer.draw(d, in: ctx)
        XCTAssertGreaterThan(nonZeroPixelCount(ctx), 1000, "Solid fill should cover many pixels")
    }

    // MARK: - Deterministic rendering: same seed → identical bitmap

    func testLineRenderingIsDeterministic() {
        var opts = Options(); opts.seed = 42

        let ctx1 = makeBitmapContext()
        CGContextRenderer.draw(gen.line(x1: 10, y1: 10, x2: 190, y2: 190, options: opts), in: ctx1)

        let ctx2 = makeBitmapContext()
        CGContextRenderer.draw(gen.line(x1: 10, y1: 10, x2: 190, y2: 190, options: opts), in: ctx2)

        XCTAssertEqual(pixelChecksum(ctx1), pixelChecksum(ctx2), "Same seed should produce identical bitmap")
    }

    func testRectangleRenderingIsDeterministic() {
        var opts = Options(); opts.seed = 42; opts.fill = "red"

        let ctx1 = makeBitmapContext()
        CGContextRenderer.draw(gen.rectangle(x: 10, y: 10, width: 180, height: 140, options: opts), in: ctx1)

        let ctx2 = makeBitmapContext()
        CGContextRenderer.draw(gen.rectangle(x: 10, y: 10, width: 180, height: 140, options: opts), in: ctx2)

        XCTAssertEqual(pixelChecksum(ctx1), pixelChecksum(ctx2))
    }

    func testEllipseRenderingIsDeterministic() {
        var opts = Options(); opts.seed = 42

        let ctx1 = makeBitmapContext()
        CGContextRenderer.draw(gen.ellipse(x: 100, y: 100, width: 150, height: 100, options: opts), in: ctx1)

        let ctx2 = makeBitmapContext()
        CGContextRenderer.draw(gen.ellipse(x: 100, y: 100, width: 150, height: 100, options: opts), in: ctx2)

        XCTAssertEqual(pixelChecksum(ctx1), pixelChecksum(ctx2))
    }

    // MARK: - Different seeds → different bitmaps

    func testDifferentSeedsDifferentBitmaps() {
        var opts1 = Options(); opts1.seed = 42
        var opts2 = Options(); opts2.seed = 99

        let ctx1 = makeBitmapContext()
        CGContextRenderer.draw(gen.rectangle(x: 10, y: 10, width: 180, height: 140, options: opts1), in: ctx1)

        let ctx2 = makeBitmapContext()
        CGContextRenderer.draw(gen.rectangle(x: 10, y: 10, width: 180, height: 140, options: opts2), in: ctx2)

        XCTAssertNotEqual(pixelChecksum(ctx1), pixelChecksum(ctx2), "Different seeds should produce different bitmaps")
    }

    // MARK: - All fill styles render visible output

    func testAllFillStylesRenderPixels() {
        for style in [FillStyle.hachure, .solid, .zigzag, .crossHatch, .dots, .dashed, .zigzagLine] {
            let ctx = makeBitmapContext()
            var opts = Options(); opts.seed = 42; opts.fill = "red"; opts.fillStyle = style
            let d = gen.rectangle(x: 20, y: 20, width: 160, height: 120, options: opts)
            CGContextRenderer.draw(d, in: ctx)
            XCTAssertGreaterThan(nonZeroPixelCount(ctx), 50, "\(style.rawValue) fill should render pixels")
        }
    }
}
