import XCTest
import CoreGraphics
@testable import RoughSwift

final class PointsOnPathTests: XCTestCase {

    func testSimpleLinePath() {
        let result = pointsOnPath("M0,0 L100,100")
        XCTAssertEqual(result.count, 1)  // 1 subpath
        XCTAssertEqual(result[0].count, 2) // start + end
    }

    func testMultipleSubpaths() {
        let result = pointsOnPath("M0,0 L50,0 M60,0 L100,0")
        XCTAssertEqual(result.count, 2)  // 2 subpaths
    }

    func testEmptyPath() {
        let result = pointsOnPath("")
        XCTAssertEqual(result.count, 0)
    }
}
