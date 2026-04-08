import XCTest
@testable import RoughSwift

final class TypesTests: XCTestCase {

    // MARK: - FillStyle

    func testFillStyleRawValues() {
        XCTAssertEqual(FillStyle.hachure.rawValue, "hachure")
        XCTAssertEqual(FillStyle.solid.rawValue, "solid")
        XCTAssertEqual(FillStyle.zigzag.rawValue, "zigzag")
        XCTAssertEqual(FillStyle.crossHatch.rawValue, "cross-hatch")
        XCTAssertEqual(FillStyle.dots.rawValue, "dots")
        XCTAssertEqual(FillStyle.dashed.rawValue, "dashed")
        XCTAssertEqual(FillStyle.zigzagLine.rawValue, "zigzag-line")
    }

    // MARK: - OpType

    func testOpTypeRawValues() {
        XCTAssertEqual(OpType.move.rawValue, "move")
        XCTAssertEqual(OpType.lineTo.rawValue, "lineTo")
        XCTAssertEqual(OpType.bcurveTo.rawValue, "bcurveTo")
    }

    // MARK: - OpSetType

    func testOpSetTypeRawValues() {
        XCTAssertEqual(OpSetType.path.rawValue, "path")
        XCTAssertEqual(OpSetType.fillPath.rawValue, "fillPath")
        XCTAssertEqual(OpSetType.fillSketch.rawValue, "fillSketch")
    }

    // MARK: - ResolvedOptions defaults

    func testResolvedOptionsDefaults() {
        let d = ResolvedOptions.defaults
        XCTAssertEqual(d.maxRandomnessOffset, 2)
        XCTAssertEqual(d.roughness, 1)
        XCTAssertEqual(d.bowing, 1)
        XCTAssertEqual(d.stroke, "#000")
        XCTAssertEqual(d.strokeWidth, 1)
        XCTAssertEqual(d.curveTightness, 0)
        XCTAssertEqual(d.curveFitting, 0.95)
        XCTAssertEqual(d.curveStepCount, 9)
        XCTAssertEqual(d.fillStyle, .hachure)
        XCTAssertEqual(d.fillWeight, -1)
        XCTAssertEqual(d.hachureAngle, -41)
        XCTAssertEqual(d.hachureGap, -1)
        XCTAssertEqual(d.dashOffset, -1)
        XCTAssertEqual(d.dashGap, -1)
        XCTAssertEqual(d.zigzagOffset, -1)
        XCTAssertEqual(d.seed, 0)
        XCTAssertEqual(d.disableMultiStroke, false)
        XCTAssertEqual(d.disableMultiStrokeFill, false)
        XCTAssertEqual(d.preserveVertices, false)
        XCTAssertEqual(d.fillShapeRoughnessGain, 0.8)
        XCTAssertNil(d.fill)
        XCTAssertNil(d.simplification)
        XCTAssertNil(d.strokeLineDash)
        XCTAssertNil(d.strokeLineDashOffset)
        XCTAssertNil(d.fillLineDash)
        XCTAssertNil(d.fillLineDashOffset)
        XCTAssertNil(d.fixedDecimalPlaceDigits)
    }

    // MARK: - Op

    func testOpCreation() {
        let op = Op(op: .move, data: [10, 20])
        XCTAssertEqual(op.op, .move)
        XCTAssertEqual(op.data, [10, 20])
    }

    // MARK: - OpSet

    func testOpSetCreation() {
        let ops = [Op(op: .move, data: [0, 0]), Op(op: .lineTo, data: [10, 10])]
        let opSet = OpSet(type: .path, ops: ops)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertEqual(opSet.ops.count, 2)
        XCTAssertNil(opSet.size)
        XCTAssertNil(opSet.path)
    }

    // MARK: - Drawable

    func testDrawableCreation() {
        let opSet = OpSet(type: .path, ops: [])
        let drawable = Drawable(shape: "line", options: .defaults, sets: [opSet])
        XCTAssertEqual(drawable.shape, "line")
        XCTAssertEqual(drawable.sets.count, 1)
    }

    // MARK: - Codable round-trip

    func testDrawableCodableRoundTrip() throws {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"
        let original = gen.rectangle(x: 0, y: 0, width: 100, height: 50, options: opts)

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Drawable.self, from: data)

        XCTAssertEqual(decoded.shape, original.shape)
        XCTAssertEqual(decoded.sets.count, original.sets.count)
        for i in 0..<original.sets.count {
            XCTAssertEqual(decoded.sets[i].type, original.sets[i].type)
            XCTAssertEqual(decoded.sets[i].ops.count, original.sets[i].ops.count)
            for j in 0..<original.sets[i].ops.count {
                XCTAssertEqual(decoded.sets[i].ops[j].op, original.sets[i].ops[j].op)
                XCTAssertEqual(decoded.sets[i].ops[j].data, original.sets[i].ops[j].data)
            }
        }
    }

    func testOptionsCodableRoundTrip() throws {
        var opts = Options()
        opts.seed = 42
        opts.fill = "blue"
        opts.fillStyle = .zigzag
        opts.roughness = 2.5

        let data = try JSONEncoder().encode(opts)
        let decoded = try JSONDecoder().decode(Options.self, from: data)

        XCTAssertEqual(decoded.seed, 42)
        XCTAssertEqual(decoded.fill, "blue")
        XCTAssertEqual(decoded.fillStyle, .zigzag)
        XCTAssertEqual(decoded.roughness, 2.5)
        XCTAssertNil(decoded.stroke) // unset fields remain nil
    }

    // MARK: - lineLength

    func testLineLengthHorizontal() {
        let length = lineLength((CGPoint(x: 0, y: 0), CGPoint(x: 3, y: 0)))
        XCTAssertEqual(length, 3, accuracy: 1e-10)
    }

    func testLineLengthVertical() {
        let length = lineLength((CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 4)))
        XCTAssertEqual(length, 4, accuracy: 1e-10)
    }

    func testLineLengthDiagonal() {
        let length = lineLength((CGPoint(x: 0, y: 0), CGPoint(x: 3, y: 4)))
        XCTAssertEqual(length, 5, accuracy: 1e-10)
    }

    func testLineLengthZero() {
        let length = lineLength((CGPoint(x: 5, y: 5), CGPoint(x: 5, y: 5)))
        XCTAssertEqual(length, 0, accuracy: 1e-10)
    }
}
