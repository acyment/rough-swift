import XCTest
import CoreGraphics
@testable import RoughSwift

/// Cross-platform determinism tests: verify Swift output matches JS Rough.js output exactly.
final class DeterminismTests: XCTestCase {

    private let gen = RoughGenerator()

    private func opts(seed: Int, fill: String? = nil, fillStyle: FillStyle? = nil, stroke: String? = nil) -> Options {
        var o = Options()
        o.seed = seed
        o.fill = fill
        o.fillStyle = fillStyle
        o.stroke = stroke
        return o
    }

    // MARK: - Line

    func testLineSeed42MatchesJS() {
        let d = gen.line(x1: 10, y1: 20, x2: 100, y2: 80, options: opts(seed: 42))
        XCTAssertEqual(d.shape, "line")
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].type, .path)
        XCTAssertEqual(d.sets[0].ops.count, 4)

        let accuracy = 1e-10
        // JS reference: LINE_OPS
        XCTAssertEqual(d.sets[0].ops[0].data[0], 8.00506480410695, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[0].data[1], 18.48315904662013, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[1].data[0], 28.672968131303787, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[1].data[1], 31.304108654893938, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[1].data[4], 100.66902442649007, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[1].data[5], 78.47809110209346, accuracy: accuracy)
        // Overlay stroke
        XCTAssertEqual(d.sets[0].ops[2].data[0], 9.756046345457435, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[2].data[1], 20.113141575828195, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[3].data[0], 35.81436395980418, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[3].data[1], 37.763288933224985, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[3].data[4], 100.62427996657789, accuracy: accuracy)
        XCTAssertEqual(d.sets[0].ops[3].data[5], 80.6182666812092, accuracy: accuracy)
    }

    // MARK: - Rectangle structure

    func testRectangleFillStructureMatchesJS() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(seed: 42, fill: "red"))
        XCTAssertEqual(d.shape, "rectangle")
        XCTAssertEqual(d.sets.count, 2)
        XCTAssertEqual(d.sets[0].type, .fillSketch) // hachure fill
        XCTAssertEqual(d.sets[1].type, .path) // stroke
        XCTAssertEqual(d.sets[1].ops.count, 16) // 4 sides * 4 ops
    }

    func testRectangleSolidFillStructureMatchesJS() {
        let d = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(seed: 42, fill: "red", fillStyle: .solid))
        XCTAssertEqual(d.sets.count, 2)
        XCTAssertEqual(d.sets[0].type, .fillPath)
        XCTAssertEqual(d.sets[1].type, .path)
    }

    // MARK: - Ellipse

    func testEllipseStructureMatchesJS() {
        let d = gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts(seed: 42))
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].ops.count, 26)
    }

    // MARK: - Path

    func testPathStructureMatchesJS() {
        let d = gen.path(d: "M10,10 L100,100 L100,10 Z", options: opts(seed: 42))
        XCTAssertEqual(d.shape, "path")
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].ops.count, 12) // 3 line segments * 4 ops
    }

    // MARK: - Curve

    func testCurveStructureMatchesJS() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let d = gen.curve(points: pts, options: opts(seed: 42))
        XCTAssertEqual(d.shape, "curve")
        XCTAssertEqual(d.sets.count, 1)
        XCTAssertEqual(d.sets[0].ops.count, 8)
    }

    // MARK: - All fill styles produce expected structure

    func testAllFillStylesStructure() {
        let testCases: [(FillStyle, Int)] = [
            (.hachure, 144),
            (.solid, 4),
            (.zigzag, 280),
            (.crossHatch, 288),
            (.dashed, 1212),
            (.zigzagLine, 1272),
        ]
        for (style, expectedFillOps) in testCases {
            let d = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts(seed: 42, fill: "blue", fillStyle: style))
            XCTAssertEqual(d.sets.count, 2, "Fill style \(style.rawValue) should have 2 sets")
            XCTAssertEqual(d.sets[0].ops.count, expectedFillOps, "Fill style \(style.rawValue) fill ops mismatch")
            XCTAssertEqual(d.sets[1].ops.count, 16, "Fill style \(style.rawValue) stroke should be 16 ops")
        }
    }

    // MARK: - Full determinism: same seed, same output, twice

    func testFullDeterminismAllShapes() {
        let shapes: [(String, () -> Drawable, () -> Drawable)] = [
            ("line", { [self] in gen.line(x1: 10, y1: 20, x2: 100, y2: 80, options: opts(seed: 99)) },
                     { [self] in gen.line(x1: 10, y1: 20, x2: 100, y2: 80, options: opts(seed: 99)) }),
            ("rect", { [self] in gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(seed: 99, fill: "red")) },
                     { [self] in gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts(seed: 99, fill: "red")) }),
            ("ellipse", { [self] in gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts(seed: 99)) },
                        { [self] in gen.ellipse(x: 50, y: 50, width: 100, height: 60, options: opts(seed: 99)) }),
            ("circle", { [self] in gen.circle(x: 50, y: 50, diameter: 100, options: opts(seed: 99)) },
                       { [self] in gen.circle(x: 50, y: 50, diameter: 100, options: opts(seed: 99)) }),
            ("polygon", { [self] in gen.polygon(points: [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)], options: opts(seed: 99)) },
                        { [self] in gen.polygon(points: [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)], options: opts(seed: 99)) }),
        ]

        for (name, make1, make2) in shapes {
            let d1 = make1()
            let d2 = make2()
            XCTAssertEqual(d1.sets.count, d2.sets.count, "\(name) set count mismatch")
            for s in 0..<d1.sets.count {
                XCTAssertEqual(d1.sets[s].ops.count, d2.sets[s].ops.count, "\(name) set[\(s)] ops count mismatch")
                for i in 0..<d1.sets[s].ops.count {
                    XCTAssertEqual(d1.sets[s].ops[i].op, d2.sets[s].ops[i].op, "\(name) set[\(s)] op[\(i)] type mismatch")
                    XCTAssertEqual(d1.sets[s].ops[i].data, d2.sets[s].ops[i].data, "\(name) set[\(s)] op[\(i)] data mismatch")
                }
            }
        }
    }
}
