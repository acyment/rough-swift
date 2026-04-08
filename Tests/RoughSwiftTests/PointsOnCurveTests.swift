import XCTest
import CoreGraphics
@testable import RoughSwift

final class PointsOnCurveTests: XCTestCase {

    // MARK: - pointsOnBezierCurves

    func testStraightLineBezierFewPoints() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 33, y: 33), .init(x: 66, y: 66), .init(x: 100, y: 100)]
        let result = pointsOnBezierCurves(pts)
        // Straight line should produce very few points
        XCTAssertEqual(result.count, 4)
    }

    func testCurvedBezierManyPoints() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 0, y: 100), .init(x: 100, y: 100), .init(x: 100, y: 0)]
        let result = pointsOnBezierCurves(pts)
        XCTAssertEqual(result.count, 37)
    }

    // MARK: - simplify (Ramer-Douglas-Peucker)

    func testSimplifyReducesPoints() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 0, y: 100), .init(x: 100, y: 100), .init(x: 100, y: 0)]
        let full = pointsOnBezierCurves(pts)
        let simplified = simplify(full, distance: 5)
        XCTAssertEqual(simplified.count, 7)
        XCTAssertLessThan(simplified.count, full.count)
    }

    // MARK: - curveToBezier

    func testCurveToBezierWith4Points() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)]
        let result = curveToBezier(pts)
        XCTAssertEqual(result.count, 10)
        let accuracy = 1e-10
        XCTAssertEqual(result[0].x, 0, accuracy: accuracy)
        XCTAssertEqual(result[0].y, 0, accuracy: accuracy)
        XCTAssertEqual(result[1].x, 5, accuracy: accuracy)
        XCTAssertEqual(result[1].y, 8.333333333333334, accuracy: accuracy)
        XCTAssertEqual(result[2].x, 20, accuracy: accuracy)
        XCTAssertEqual(result[2].y, 46.666666666666664, accuracy: accuracy)
        XCTAssertEqual(result[3].x, 30, accuracy: accuracy)
        XCTAssertEqual(result[3].y, 50, accuracy: accuracy)
    }

    func testCurveToBezierWith3Points() {
        let pts: [CGPoint] = [.init(x: 0, y: 0), .init(x: 50, y: 50), .init(x: 100, y: 0)]
        let result = curveToBezier(pts)
        XCTAssertEqual(result.count, 4) // p0, p1, p2, p2
    }
}
