import XCTest
@testable import RoughSwift

final class PathDataParserTests: XCTestCase {

    // MARK: - parsePath

    func testParseSimplePath() {
        let segments = parsePath("M10,10 L20,20 Z")
        XCTAssertEqual(segments.count, 3)
        XCTAssertEqual(segments[0].key, "M")
        XCTAssertEqual(segments[0].data, [10, 10])
        XCTAssertEqual(segments[1].key, "L")
        XCTAssertEqual(segments[1].data, [20, 20])
        XCTAssertEqual(segments[2].key, "Z")
        XCTAssertEqual(segments[2].data, [])
    }

    func testParseCubicBezier() {
        let segments = parsePath("M 0 0 C 10 20 30 40 50 60")
        XCTAssertEqual(segments.count, 2)
        XCTAssertEqual(segments[1].key, "C")
        XCTAssertEqual(segments[1].data, [10, 20, 30, 40, 50, 60])
    }

    func testParseEmptyString() {
        let segments = parsePath("")
        XCTAssertEqual(segments.count, 0)
    }

    // MARK: - absolutize

    func testAbsolutizeRelativeCommands() {
        let segments = absolutize(parsePath("m10,10 l10,10 l20,0"))
        XCTAssertEqual(segments.count, 3)
        XCTAssertEqual(segments[0].key, "M")
        XCTAssertEqual(segments[0].data, [10, 10])
        XCTAssertEqual(segments[1].key, "L")
        XCTAssertEqual(segments[1].data, [20, 20])
        XCTAssertEqual(segments[2].key, "L")
        XCTAssertEqual(segments[2].data, [40, 20])
    }

    // MARK: - normalize

    func testNormalizeHV() {
        let segments = normalize(absolutize(parsePath("M0,0 H50 V30 Z")))
        XCTAssertEqual(segments.count, 4)
        XCTAssertEqual(segments[0].key, "M")
        XCTAssertEqual(segments[1].key, "L")
        XCTAssertEqual(segments[1].data, [50, 0])
        XCTAssertEqual(segments[2].key, "L")
        XCTAssertEqual(segments[2].data, [50, 30])
        XCTAssertEqual(segments[3].key, "Z")
    }

    func testNormalizeQuadratic() {
        let segments = normalize(absolutize(parsePath("M0,0 Q25,50 50,0")))
        XCTAssertEqual(segments.count, 2)
        XCTAssertEqual(segments[1].key, "C")
        let accuracy = 1e-10
        XCTAssertEqual(segments[1].data[0], 16.666666666666668, accuracy: accuracy)
        XCTAssertEqual(segments[1].data[1], 33.333333333333336, accuracy: accuracy)
        XCTAssertEqual(segments[1].data[4], 50, accuracy: accuracy)
        XCTAssertEqual(segments[1].data[5], 0, accuracy: accuracy)
    }

    func testNormalizeArc() {
        let segments = normalize(absolutize(parsePath("M10,80 A25,25 0 0,1 50,25")))
        XCTAssertEqual(segments.count, 3)
        XCTAssertEqual(segments[0].key, "M")
        XCTAssertEqual(segments[1].key, "C")
        XCTAssertEqual(segments[2].key, "C")
        let accuracy = 1e-6
        XCTAssertEqual(segments[1].data[0], -11.16950986235, accuracy: accuracy)
        XCTAssertEqual(segments[1].data[1], 64.6039928106976, accuracy: accuracy)
        XCTAssertEqual(segments[2].data[4], 50, accuracy: accuracy)
        XCTAssertEqual(segments[2].data[5], 25, accuracy: accuracy)
    }

    func testNormalizeReducesToMLCZ() {
        let segments = normalize(absolutize(parsePath("M0,0 H50 V30 Q60,60 80,30 S100,0 120,30 Z")))
        for segment in segments {
            XCTAssertTrue(["M", "L", "C", "Z"].contains(segment.key), "Unexpected command: \(segment.key)")
        }
    }
}
