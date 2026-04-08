import XCTest
import CoreGraphics
@testable import RoughSwift

// Note: UIKit UIView tests require a host app and iOS simulator.
// We test RoughLayer since CALayer works on macOS too.

final class RoughLayerTests: XCTestCase {

    func testRoughLayerCreation() {
        let layer = RoughLayer()
        XCTAssertNotNil(layer.generator)
        XCTAssertEqual(layer.drawables.count, 0)
    }

    func testRoughLayerAddDrawable() {
        let layer = RoughLayer()
        var opts = Options()
        opts.seed = 42
        let d = layer.generator.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts)
        layer.drawables.append(d)
        XCTAssertEqual(layer.drawables.count, 1)
    }

    func testRoughLayerClear() {
        let layer = RoughLayer()
        var opts = Options()
        opts.seed = 42
        layer.drawables.append(layer.generator.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts))
        layer.drawables.append(layer.generator.rectangle(x: 10, y: 10, width: 50, height: 50, options: opts))
        XCTAssertEqual(layer.drawables.count, 2)
        layer.clear()
        XCTAssertEqual(layer.drawables.count, 0)
    }

    func testRoughLayerConvenienceLine() {
        let layer = RoughLayer()
        var opts = Options()
        opts.seed = 42
        layer.line(from: .init(x: 0, y: 0), to: .init(x: 100, y: 100), options: opts)
        XCTAssertEqual(layer.drawables.count, 1)
        XCTAssertEqual(layer.drawables[0].shape, "line")
    }

    func testRoughLayerConvenienceRectangle() {
        let layer = RoughLayer()
        var opts = Options()
        opts.seed = 42
        layer.rectangle(CGRect(x: 0, y: 0, width: 100, height: 50), options: opts)
        XCTAssertEqual(layer.drawables.count, 1)
        XCTAssertEqual(layer.drawables[0].shape, "rectangle")
    }

    func testRoughLayerConvenienceAllShapes() {
        let layer = RoughLayer()
        var opts = Options()
        opts.seed = 42
        layer.line(from: .zero, to: .init(x: 100, y: 100), options: opts)
        layer.rectangle(CGRect(x: 0, y: 0, width: 100, height: 50), options: opts)
        layer.ellipse(center: .init(x: 50, y: 50), width: 80, height: 60, options: opts)
        layer.circle(center: .init(x: 50, y: 50), diameter: 80, options: opts)
        layer.polygon(points: [.init(x: 0, y: 0), .init(x: 100, y: 0), .init(x: 50, y: 80)], options: opts)
        layer.arc(center: .init(x: 50, y: 50), width: 80, height: 80, start: 0, stop: .pi, options: opts)
        layer.curve(points: [.init(x: 0, y: 0), .init(x: 30, y: 50), .init(x: 60, y: 20), .init(x: 100, y: 80)], options: opts)
        layer.path("M10,10 L100,100", options: opts)
        XCTAssertEqual(layer.drawables.count, 8)
    }
}
