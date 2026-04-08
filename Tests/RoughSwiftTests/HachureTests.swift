import XCTest
import CoreGraphics
@testable import RoughSwift

final class HachureTests: XCTestCase {

    private let square: [CGPoint] = [
        .init(x: 0, y: 0), .init(x: 100, y: 0),
        .init(x: 100, y: 100), .init(x: 0, y: 100)
    ]

    func testHorizontalHachureCount() {
        let lines = hachureLines(polygons: [square], gap: 10, angle: 0)
        XCTAssertEqual(lines.count, 10)
    }

    func testDiagonalHachureCount() {
        let lines = hachureLines(polygons: [square], gap: 10, angle: 45)
        XCTAssertEqual(lines.count, 15)
    }

    func testSmallerGapMoreLines() {
        let lines = hachureLines(polygons: [square], gap: 5, angle: 0)
        XCTAssertEqual(lines.count, 20)
    }

    func testEmptyPolygon() {
        let lines = hachureLines(polygons: [[]], gap: 10, angle: 0)
        XCTAssertEqual(lines.count, 0)
    }

    func testHachureLinesAreHorizontalAtAngle0() {
        let lines = hachureLines(polygons: [square], gap: 10, angle: 0)
        for line in lines {
            // All y-coordinates should match for horizontal lines
            XCTAssertEqual(line.0.y, line.1.y, accuracy: 1e-6)
        }
    }
}
