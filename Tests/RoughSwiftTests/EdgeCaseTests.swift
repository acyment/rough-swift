import XCTest
import CoreGraphics
@testable import RoughSwift

/// Edge case and stress tests: verify no crashes, NaN, Inf, or infinite loops.
final class EdgeCaseTests: XCTestCase {

    private let gen = RoughGenerator()

    private func opts(seed: Int = 42, roughness: Double? = nil, fill: String? = nil, fillStyle: FillStyle? = nil, stroke: String? = nil) -> Options {
        var o = Options()
        o.seed = seed
        o.roughness = roughness
        o.fill = fill
        o.fillStyle = fillStyle
        o.stroke = stroke
        return o
    }

    private func assertNoNaN(_ drawable: Drawable, _ msg: String = "") {
        for (si, set) in drawable.sets.enumerated() {
            for (oi, op) in set.ops.enumerated() {
                for (di, val) in op.data.enumerated() {
                    XCTAssertFalse(val.isNaN, "NaN at set[\(si)].ops[\(oi)].data[\(di)] \(msg)")
                    XCTAssertFalse(val.isInfinite, "Inf at set[\(si)].ops[\(oi)].data[\(di)] \(msg)")
                }
            }
        }
    }

    // MARK: - Zero-size shapes

    func testZeroSizeRectangle() {
        let d = gen.rectangle(x: 0, y: 0, width: 0, height: 0, options: opts())
        assertNoNaN(d, "zero rect")
    }

    func testZeroSizeEllipse() {
        let d = gen.ellipse(x: 50, y: 50, width: 0, height: 0, options: opts())
        assertNoNaN(d, "zero ellipse")
    }

    func testZeroDiameterCircle() {
        let d = gen.circle(x: 50, y: 50, diameter: 0, options: opts())
        assertNoNaN(d, "zero circle")
    }

    func testZeroLengthLine() {
        let d = gen.line(x1: 50, y1: 50, x2: 50, y2: 50, options: opts())
        assertNoNaN(d, "zero line")
    }

    // MARK: - Very large shapes

    func testLargeRectangle() {
        let d = gen.rectangle(x: 0, y: 0, width: 10000, height: 10000, options: opts())
        assertNoNaN(d, "large rect")
        XCTAssertGreaterThan(d.sets.count, 0)
    }

    // MARK: - Very small shapes

    func testTinyRectangle() {
        let d = gen.rectangle(x: 0, y: 0, width: 1, height: 1, options: opts())
        assertNoNaN(d, "tiny rect")
    }

    // MARK: - Extreme roughness

    func testZeroRoughness() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(roughness: 0))
        assertNoNaN(d, "roughness=0")
    }

    func testVerySmallRoughness() {
        let d = gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts(roughness: 0.001))
        assertNoNaN(d, "roughness=0.001")
    }

    func testHighRoughness() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(roughness: 100))
        assertNoNaN(d, "roughness=100")
    }

    // MARK: - Empty inputs

    func testEmptyPath() {
        let d = gen.path(d: "", options: opts())
        XCTAssertEqual(d.sets.count, 0)
    }

    func testEmptyPolygon() {
        let d = gen.polygon(points: [], options: opts())
        assertNoNaN(d, "empty polygon")
    }

    func testSinglePointPolygon() {
        let d = gen.polygon(points: [CGPoint(x: 50, y: 50)], options: opts())
        assertNoNaN(d, "single point polygon")
    }

    func testTwoPointPolygon() {
        let d = gen.polygon(points: [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 100)], options: opts())
        assertNoNaN(d, "two point polygon")
    }

    func testEmptyCurve() {
        let d = gen.curve(points: [], options: opts())
        assertNoNaN(d, "empty curve")
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].ops.count, 0)
    }

    // MARK: - Malformed SVG paths

    func testMalformedPath() {
        let d = gen.path(d: "not a path", options: opts())
        assertNoNaN(d, "malformed path")
    }

    func testPathWithOnlyMove() {
        let d = gen.path(d: "M10,10", options: opts())
        assertNoNaN(d, "move-only path")
    }

    // MARK: - Negative dimensions

    func testNegativeWidthRectangle() {
        let d = gen.rectangle(x: 100, y: 100, width: -50, height: -30, options: opts())
        assertNoNaN(d, "negative rect")
    }

    func testNegativeEllipse() {
        let d = gen.ellipse(x: 50, y: 50, width: -100, height: -60, options: opts())
        assertNoNaN(d, "negative ellipse")
    }

    // MARK: - Arc edge cases

    func testArcNegativeAngles() {
        let d = gen.arc(x: 50, y: 50, width: 100, height: 100, start: -Double.pi, stop: 0, options: opts())
        assertNoNaN(d, "negative arc angles")
    }

    func testArcFullCircle() {
        let d = gen.arc(x: 50, y: 50, width: 100, height: 100, start: 0, stop: Double.pi * 2, options: opts())
        assertNoNaN(d, "full circle arc")
    }

    func testArcVeryLargeAngles() {
        let d = gen.arc(x: 50, y: 50, width: 100, height: 100, start: -100, stop: 100, options: opts())
        assertNoNaN(d, "large angle arc")
    }

    // MARK: - Stroke and fill combinations

    func testNoStrokeNoFill() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(stroke: "none"))
        XCTAssertEqual(d.sets.count, 0)
    }

    func testFillOnlyNoStroke() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(fill: "red", stroke: "none"))
        XCTAssertEqual(d.sets.count, 1)
    }

    // MARK: - Seed edge cases

    func testLargeSeed() {
        let d = gen.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts(seed: 2147483647))
        assertNoNaN(d, "max seed")
    }

    func testSeedOne() {
        let d = gen.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts(seed: 1))
        assertNoNaN(d, "seed=1")
    }

    // MARK: - Fill styles with fill + various shapes

    func testAllFillStylesOnEllipse() {
        for style in [FillStyle.hachure, .solid, .zigzag, .crossHatch, .dots, .dashed, .zigzagLine] {
            let d = gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts(fill: "red", fillStyle: style))
            assertNoNaN(d, "ellipse fill=\(style.rawValue)")
            XCTAssertGreaterThan(d.sets.count, 0, "ellipse fill=\(style.rawValue) should have sets")
        }
    }

    func testAllFillStylesOnPolygon() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 100, y: 100), .init(x: 0, y: 100)]
        for style in [FillStyle.hachure, .solid, .zigzag, .crossHatch, .dots, .dashed, .zigzagLine] {
            let d = gen.polygon(points: pts, options: opts(fill: "blue", fillStyle: style))
            assertNoNaN(d, "polygon fill=\(style.rawValue)")
        }
    }

    // MARK: - CGContext rendering of edge cases

    func testRenderZeroSizeDoesNotCrash() {
        let ctx = CGContext(data: nil, width: 100, height: 100, bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let d = gen.rectangle(x: 0, y: 0, width: 0, height: 0, options: opts())
        CGContextRenderer.draw(d, in: ctx)
    }

    func testRenderHighRoughnessDoesNotCrash() {
        let ctx = CGContext(data: nil, width: 200, height: 200, bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts(roughness: 50, fill: "red"))
        CGContextRenderer.draw(d, in: ctx)
    }
}
