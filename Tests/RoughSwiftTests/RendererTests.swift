import XCTest
@testable import RoughSwift

final class RendererTests: XCTestCase {

    private func opts(seed: Int, preserveVertices: Bool = false, disableMultiStroke: Bool = false) -> ResolvedOptions {
        var o = ResolvedOptions.defaults
        o.seed = seed
        o.preserveVertices = preserveVertices
        o.disableMultiStroke = disableMultiStroke
        return o
    }

    // MARK: - _doubleLine basic

    func testDoubleLineProduces4Ops() {
        var o = opts(seed: 42)
        let result = Renderer.doubleLine(x1: 10, y1: 20, x2: 100, y2: 80, o: &o)
        // 2 ops per stroke * 2 strokes = 4
        XCTAssertEqual(result.count, 4)
        XCTAssertEqual(result[0].op, .move)
        XCTAssertEqual(result[1].op, .bcurveTo)
        XCTAssertEqual(result[2].op, .move)
        XCTAssertEqual(result[3].op, .bcurveTo)
    }

    func testDoubleLineMatchesJSOutput() {
        var o = opts(seed: 42)
        let result = Renderer.doubleLine(x1: 10, y1: 20, x2: 100, y2: 80, o: &o)
        let accuracy = 1e-10

        // Primary stroke move
        XCTAssertEqual(result[0].data[0], 8.00506480410695, accuracy: accuracy)
        XCTAssertEqual(result[0].data[1], 18.48315904662013, accuracy: accuracy)
        // Primary stroke bcurveTo
        XCTAssertEqual(result[1].data[0], 28.672968131303787, accuracy: accuracy)
        XCTAssertEqual(result[1].data[1], 31.304108654893938, accuracy: accuracy)
        XCTAssertEqual(result[1].data[2], 44.594427483901384, accuracy: accuracy)
        XCTAssertEqual(result[1].data[3], 45.79531560260803, accuracy: accuracy)
        XCTAssertEqual(result[1].data[4], 100.66902442649007, accuracy: accuracy)
        XCTAssertEqual(result[1].data[5], 78.47809110209346, accuracy: accuracy)
        // Overlay stroke move
        XCTAssertEqual(result[2].data[0], 9.756046345457435, accuracy: accuracy)
        XCTAssertEqual(result[2].data[1], 20.113141575828195, accuracy: accuracy)
        // Overlay stroke bcurveTo
        XCTAssertEqual(result[3].data[0], 35.81436395980418, accuracy: accuracy)
        XCTAssertEqual(result[3].data[1], 37.763288933224985, accuracy: accuracy)
        XCTAssertEqual(result[3].data[2], 63.69598608985544, accuracy: accuracy)
        XCTAssertEqual(result[3].data[3], 55.6438065910712, accuracy: accuracy)
        XCTAssertEqual(result[3].data[4], 100.62427996657789, accuracy: accuracy)
        XCTAssertEqual(result[3].data[5], 80.6182666812092, accuracy: accuracy)
    }

    // MARK: - preserveVertices

    func testDoubleLinePreserveVertices() {
        var o = opts(seed: 42, preserveVertices: true)
        let result = Renderer.doubleLine(x1: 10, y1: 20, x2: 100, y2: 80, o: &o)
        let accuracy = 1e-10

        // Move should be exact start point
        XCTAssertEqual(result[0].data[0], 10, accuracy: accuracy)
        XCTAssertEqual(result[0].data[1], 20, accuracy: accuracy)
        // End of bcurveTo should be exact end point
        XCTAssertEqual(result[1].data[4], 100, accuracy: accuracy)
        XCTAssertEqual(result[1].data[5], 80, accuracy: accuracy)
        // Overlay too
        XCTAssertEqual(result[2].data[0], 10, accuracy: accuracy)
        XCTAssertEqual(result[2].data[1], 20, accuracy: accuracy)
        XCTAssertEqual(result[3].data[4], 100, accuracy: accuracy)
        XCTAssertEqual(result[3].data[5], 80, accuracy: accuracy)

        // Verify JS reference for control points
        XCTAssertEqual(result[1].data[0], 26.107693535089492, accuracy: accuracy)
        XCTAssertEqual(result[1].data[1], 30.934074794687334, accuracy: accuracy)
    }

    // MARK: - disableMultiStroke

    func testDoubleLineDisableMultiStroke() {
        var o = opts(seed: 42, disableMultiStroke: true)
        let result = Renderer.doubleLine(x1: 10, y1: 20, x2: 100, y2: 80, o: &o)
        // Only primary stroke: move + bcurveTo = 2 ops
        XCTAssertEqual(result.count, 2)
    }

    // MARK: - line() returns OpSet

    func testLineReturnsPathOpSet() {
        var o = opts(seed: 42)
        let opSet = Renderer.line(x1: 10, y1: 20, x2: 100, y2: 80, o: &o)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertEqual(opSet.ops.count, 4)
    }

    // MARK: - linearPath

    func testLinearPathWithMultiplePoints() {
        var o = opts(seed: 42)
        let points = [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0), CGPoint(x: 50, y: 50)]
        let opSet = Renderer.linearPath(points: points, close: false, o: &o)
        XCTAssertEqual(opSet.type, .path)
        // 2 segments * 4 ops each = 8
        XCTAssertEqual(opSet.ops.count, 8)
    }

    func testLinearPathClosed() {
        var o = opts(seed: 42)
        let points = [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0), CGPoint(x: 50, y: 50)]
        let opSet = Renderer.linearPath(points: points, close: true, o: &o)
        // 3 segments (including closing) * 4 ops each = 12
        XCTAssertEqual(opSet.ops.count, 12)
    }

    func testLinearPathTwoPoints() {
        var o = opts(seed: 42)
        let points = [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0)]
        let opSet = Renderer.linearPath(points: points, close: false, o: &o)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertEqual(opSet.ops.count, 4) // same as line()
    }

    func testLinearPathEmpty() {
        var o = opts(seed: 42)
        let opSet = Renderer.linearPath(points: [], close: false, o: &o)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertEqual(opSet.ops.count, 0)
    }

    func testLinearPathSinglePoint() {
        var o = opts(seed: 42)
        let opSet = Renderer.linearPath(points: [CGPoint(x: 5, y: 5)], close: false, o: &o)
        XCTAssertEqual(opSet.ops.count, 0)
    }

    // MARK: - polygon

    func testPolygonClosesPath() {
        var o = opts(seed: 42)
        let points = [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0), CGPoint(x: 50, y: 50)]
        let opSet = Renderer.polygon(points: points, o: &o)
        // 3 segments * 4 ops = 12
        XCTAssertEqual(opSet.ops.count, 12)
    }

    // MARK: - rectangle

    func testRectangleProduces16Ops() {
        var o = opts(seed: 42)
        let opSet = Renderer.rectangle(x: 0, y: 0, width: 100, height: 50, o: &o)
        XCTAssertEqual(opSet.type, .path)
        // 4 sides * 4 ops each = 16
        XCTAssertEqual(opSet.ops.count, 16)
    }

    // MARK: - curve

    func testCurveWith4Points() {
        var o = opts(seed: 42)
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let opSet = Renderer.curve(points: pts, o: &o)
        XCTAssertEqual(opSet.type, .path)
        // 4 ops for primary + 4 for overlay = 8
        XCTAssertEqual(opSet.ops.count, 8)
    }

    func testCurveMatchesJSFirstOps() {
        var o = opts(seed: 42)
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let opSet = Renderer.curve(points: pts, o: &o)
        let accuracy = 1e-10

        // First op: move
        XCTAssertEqual(opSet.ops[0].op, .move)
        XCTAssertEqual(opSet.ops[0].data[0], -0.5861158244311809, accuracy: accuracy)
        XCTAssertEqual(opSet.ops[0].data[1], -1.1969611175358295, accuracy: accuracy)

        // Second op: bcurveTo
        XCTAssertEqual(opSet.ops[1].op, .bcurveTo)
        XCTAssertEqual(opSet.ops[1].data[0], 4.4618224509060385, accuracy: accuracy)
        XCTAssertEqual(opSet.ops[1].data[1], 7.164861018707356, accuracy: accuracy)
        XCTAssertEqual(opSet.ops[1].data[4], 29.089895427972078, accuracy: accuracy)
        XCTAssertEqual(opSet.ops[1].data[5], 50.34220364019275, accuracy: accuracy)
    }

    func testCurveEmpty() {
        var o = opts(seed: 42)
        let opSet = Renderer.curve(points: [], o: &o)
        XCTAssertEqual(opSet.ops.count, 0)
    }

    func testCurveDisableMultiStroke() {
        var o = opts(seed: 42, disableMultiStroke: true)
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let opSet = Renderer.curve(points: pts, o: &o)
        // Only primary stroke = 4 ops
        XCTAssertEqual(opSet.ops.count, 4)
    }

    // MARK: - ellipse

    func testEllipseReturnsPathOpSet() {
        var o = opts(seed: 42)
        let opSet = Renderer.ellipse(x: 50, y: 50, width: 100, height: 60, o: &o)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    func testEllipseWithParamsReturnsEstimatedPoints() {
        var o = opts(seed: 42)
        let params = Renderer.generateEllipseParams(width: 100, height: 60, o: &o)
        let result = Renderer.ellipseWithParams(x: 50, y: 50, o: &o, ellipseParams: params)
        XCTAssertEqual(result.opset.type, .path)
        XCTAssertGreaterThan(result.estimatedPoints.count, 0)
    }

    // MARK: - solidFillPolygon

    func testSolidFillPolygonReturnsFillPath() {
        var o = opts(seed: 42)
        let polygons: [[CGPoint]] = [
            [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 100, y: 100), .init(x: 0, y: 100)]
        ]
        let opSet = Renderer.solidFillPolygon(polygonList: polygons, o: &o)
        XCTAssertEqual(opSet.type, .fillPath)
        // 1 move + 3 lineTo = 4 ops
        XCTAssertEqual(opSet.ops.count, 4)
        XCTAssertEqual(opSet.ops[0].op, .move)
        XCTAssertEqual(opSet.ops[1].op, .lineTo)
    }

    func testSolidFillPolygonEmptyPolygons() {
        var o = opts(seed: 42)
        let opSet = Renderer.solidFillPolygon(polygonList: [], o: &o)
        XCTAssertEqual(opSet.type, .fillPath)
        XCTAssertEqual(opSet.ops.count, 0)
    }

    // MARK: - arc

    func testArcReturnsPathOpSet() {
        var o = opts(seed: 42)
        let opSet = Renderer.arc(x: 50, y: 50, width: 100, height: 100, start: 0, stop: .pi, closed: false, roughClosure: false, o: &o)
        XCTAssertEqual(opSet.type, .path)
        XCTAssertGreaterThan(opSet.ops.count, 0)
    }

    // MARK: - svgPath

    func testSvgPathSimpleLine() {
        var o = opts(seed: 42)
        let opSet = Renderer.svgPath(path: "M 10 10 L 100 100", o: &o)
        XCTAssertEqual(opSet.type, .path)
        // One line segment = 4 ops (doubleLine)
        XCTAssertEqual(opSet.ops.count, 4)
    }

    func testSvgPathWithClose() {
        var o = opts(seed: 42)
        let opSet = Renderer.svgPath(path: "M0,0 L100,0 L100,100 Z", o: &o)
        XCTAssertEqual(opSet.type, .path)
        // 3 line segments = 12 ops
        XCTAssertEqual(opSet.ops.count, 12)
    }

    func testArcClosedAddsExtraOps() {
        var o1 = opts(seed: 42)
        let open = Renderer.arc(x: 50, y: 50, width: 100, height: 100, start: 0, stop: .pi, closed: false, roughClosure: false, o: &o1)
        var o2 = opts(seed: 42)
        let closed = Renderer.arc(x: 50, y: 50, width: 100, height: 100, start: 0, stop: .pi, closed: true, roughClosure: false, o: &o2)
        XCTAssertGreaterThan(closed.ops.count, open.ops.count)
    }
}
