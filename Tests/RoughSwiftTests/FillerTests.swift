import XCTest
import CoreGraphics
@testable import RoughSwift

final class FillerTests: XCTestCase {

    private let square: [[CGPoint]] = [[
        .init(x: 0, y: 0), .init(x: 100, y: 0),
        .init(x: 100, y: 100), .init(x: 0, y: 100)
    ]]

    private func opts(seed: Int) -> ResolvedOptions {
        var o = ResolvedOptions.defaults
        o.seed = seed
        return o
    }

    // MARK: - polygonHachureLines wrapper

    func testPolygonHachureLinesProducesLines() {
        var o = opts(seed: 42)
        let lines = polygonHachureLines(square, o: &o)
        XCTAssertGreaterThan(lines.count, 0)
    }

    // MARK: - HachureFiller

    func testHachureFillerReturnsFillSketch() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = HachureFiller(helper: helper)
        let opSet = filler.fillPolygons(square, o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - HatchFiller (cross-hatch)

    func testHatchFillerMoreOpsThanHachure() {
        var o1 = opts(seed: 42)
        var o2 = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let hachure = HachureFiller(helper: helper)
        let hatch = HatchFiller(helper: helper)
        let r1 = hachure.fillPolygons(square, o: &o1)
        let r2 = hatch.fillPolygons(square, o: &o2)
        XCTAssertGreaterThan(r2.ops.count, r1.ops.count)
    }

    // MARK: - ZigZagFiller

    func testZigZagFillerReturnsFillSketch() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = ZigZagFiller(helper: helper)
        let opSet = filler.fillPolygons(square, o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - ZigZagLineFiller

    func testZigZagLineFillerReturnsFillSketch() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = ZigZagLineFiller(helper: helper)
        let opSet = filler.fillPolygons(square, o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - DashedFiller

    func testDashedFillerReturnsFillSketch() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = DashedFiller(helper: helper)
        let opSet = filler.fillPolygons(square, o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - DotFiller

    func testDotFillerReturnsFillSketch() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = DotFiller(helper: helper)
        let opSet = filler.fillPolygons(square, o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - getFiller factory

    func testGetFillerReturnsCorrectTypes() {
        let helper = Renderer.renderHelper()
        var o = opts(seed: 42)

        o.fillStyle = .hachure
        let f1 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f1 is HachureFiller)

        o.fillStyle = .crossHatch
        let f2 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f2 is HatchFiller)

        o.fillStyle = .zigzag
        let f3 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f3 is ZigZagFiller)

        o.fillStyle = .zigzagLine
        let f4 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f4 is ZigZagLineFiller)

        o.fillStyle = .dots
        let f5 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f5 is DotFiller)

        o.fillStyle = .dashed
        let f6 = getFiller(o: o, helper: helper)
        XCTAssertTrue(f6 is DashedFiller)
    }

    // MARK: - DotFiller determinism (fix JS Math.random() bug)

    func testDotFillerIsDeterministicWithSeed() {
        let helper = Renderer.renderHelper()
        var o1 = opts(seed: 42)
        var o2 = opts(seed: 42)
        let filler1 = DotFiller(helper: helper)
        let filler2 = DotFiller(helper: helper)
        let r1 = filler1.fillPolygons(square, o: &o1)
        let r2 = filler2.fillPolygons(square, o: &o2)
        XCTAssertEqual(r1.ops.count, r2.ops.count)
        for i in 0..<r1.ops.count {
            XCTAssertEqual(r1.ops[i].data, r2.ops[i].data)
        }
    }

    // MARK: - Empty polygon

    func testHachureFillerEmptyPolygon() {
        var o = opts(seed: 42)
        let helper = Renderer.renderHelper()
        let filler = HachureFiller(helper: helper)
        let opSet = filler.fillPolygons([[]], o: &o)
        XCTAssertEqual(opSet.type, .fillSketch)
        XCTAssertEqual(opSet.ops.count, 0)
    }
}
