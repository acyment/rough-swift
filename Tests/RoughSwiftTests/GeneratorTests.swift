import XCTest
import CoreGraphics
@testable import RoughSwift

final class GeneratorTests: XCTestCase {

    // MARK: - Options resolution

    func testDefaultOptionsMatchJS() {
        let gen = RoughGenerator()
        let o = gen.defaultOptions
        XCTAssertEqual(o.roughness, 1)
        XCTAssertEqual(o.seed, 0)
        XCTAssertEqual(o.fillStyle, .hachure)
    }

    func testOptionsOverride() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.roughness = 3
        opts.seed = 42
        let resolved = gen.resolveOptions(opts)
        XCTAssertEqual(resolved.roughness, 3)
        XCTAssertEqual(resolved.seed, 42)
        XCTAssertEqual(resolved.bowing, 1) // default kept
    }

    func testNewSeed() {
        let seed = RoughGenerator.newSeed()
        XCTAssertGreaterThanOrEqual(seed, 0)
        XCTAssertLessThan(seed, 1 << 31)
    }

    // MARK: - line

    func testLine() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.line(x1: 10, y1: 20, x2: 100, y2: 80, options: opts)
        XCTAssertEqual(d.shape, "line")
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].type, .path)
    }

    // MARK: - rectangle

    func testRectangleStrokeOnly() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts)
        XCTAssertEqual(d.shape, "rectangle")
        XCTAssertEqual(d.sets.count, 1) // stroke only, no fill
    }

    func testRectangleWithFill() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts)
        XCTAssertEqual(d.sets.count, 2) // fill + stroke
    }

    func testRectangleSolidFill() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        opts.fillStyle = .solid
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts)
        XCTAssertEqual(d.sets.count, 2)
        XCTAssertEqual(d.sets[0].type, .fillPath) // solid fill first
        XCTAssertEqual(d.sets[1].type, .path) // stroke second
    }

    func testRectangleNoStroke() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        opts.stroke = "none"
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts)
        XCTAssertEqual(d.sets.count, 1) // fill only
    }

    // MARK: - ellipse

    func testEllipse() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts)
        XCTAssertEqual(d.shape, "ellipse")
        XCTAssertEqual(d.sets.count, 1)
    }

    // MARK: - circle

    func testCircle() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.circle(x: 50, y: 50, diameter: 100, options: opts)
        XCTAssertEqual(d.shape, "circle")
    }

    // MARK: - polygon

    func testPolygon() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)]
        let d = gen.polygon(points: pts, options: opts)
        XCTAssertEqual(d.shape, "polygon")
        XCTAssertEqual(d.sets.count, 1)
    }

    func testPolygonWithFill() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "blue"
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)]
        let d = gen.polygon(points: pts, options: opts)
        XCTAssertEqual(d.sets.count, 2)
    }

    // MARK: - arc

    func testArc() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.arc(x: 50, y: 50, width: 100, height: 100, start: 0, stop: .pi, options: opts)
        XCTAssertEqual(d.shape, "arc")
    }

    // MARK: - curve

    func testCurve() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let d = gen.curve(points: pts, options: opts)
        XCTAssertEqual(d.shape, "curve")
    }

    // MARK: - path

    func testPath() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.path(d: "M10,10 L100,100", options: opts)
        XCTAssertEqual(d.shape, "path")
        XCTAssertGreaterThan(d.sets.count, 0)
    }

    func testPathEmpty() {
        let gen = RoughGenerator()
        let d = gen.path(d: "")
        XCTAssertEqual(d.shape, "path")
        XCTAssertEqual(d.sets.count, 0)
    }

    // MARK: - opsToPath

    func testOpsToPath() {
        let gen = RoughGenerator()
        let ops = [
            Op(op: .move, data: [10, 20]),
            Op(op: .lineTo, data: [30, 40]),
            Op(op: .bcurveTo, data: [1, 2, 3, 4, 5, 6]),
        ]
        let opSet = OpSet(type: .path, ops: ops)
        let result = gen.opsToPath(opSet)
        XCTAssertTrue(result.contains("M10"))
        XCTAssertTrue(result.contains("L30"))
        XCTAssertTrue(result.contains("C1"))
    }

    func testOpsToPathFixedDecimals() {
        let gen = RoughGenerator()
        let ops = [Op(op: .move, data: [10.123456, 20.654321])]
        let opSet = OpSet(type: .path, ops: ops)
        let result = gen.opsToPath(opSet, fixedDecimals: 2)
        XCTAssertTrue(result.contains("10.12"))
        XCTAssertTrue(result.contains("20.65"))
    }

    // MARK: - toPaths

    func testToPaths() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d = gen.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts)
        let paths = gen.toPaths(d)
        XCTAssertEqual(paths.count, 1)
        XCTAssertEqual(paths[0].stroke, "#000")
        XCTAssertEqual(paths[0].strokeWidth, 1)
        XCTAssertEqual(paths[0].fill, "none")
    }

    // MARK: - Determinism

    func testSameSeedProducesSameDrawable() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        let d1 = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts)
        let d2 = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts)
        XCTAssertEqual(d1.sets.count, d2.sets.count)
        for i in 0..<d1.sets.count {
            XCTAssertEqual(d1.sets[i].ops.count, d2.sets[i].ops.count)
            for j in 0..<d1.sets[i].ops.count {
                XCTAssertEqual(d1.sets[i].ops[j].data, d2.sets[i].ops[j].data)
            }
        }
    }
}
