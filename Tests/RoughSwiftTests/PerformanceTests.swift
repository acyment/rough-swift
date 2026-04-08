import XCTest
import CoreGraphics
@testable import RoughSwift

final class PerformanceTests: XCTestCase {

    func testGenerate1000Rectangles() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42
        opts.fill = "red"

        measure {
            for i in 0..<1000 {
                opts.seed = i
                let _ = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts)
            }
        }
    }

    func testRender1000Rectangles() {
        let gen = RoughGenerator()
        var opts = Options()
        opts.seed = 42

        // Pre-generate drawables
        var drawables: [Drawable] = []
        for i in 0..<1000 {
            opts.seed = i
            drawables.append(gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts))
        }

        let ctx = CGContext(
            data: nil, width: 200, height: 200,
            bitsPerComponent: 8, bytesPerRow: 200 * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!

        measure {
            for d in drawables {
                CGContextRenderer.draw(d, in: ctx)
            }
        }
    }

    func testGenerate1000Lines() {
        let gen = RoughGenerator()
        var opts = Options()

        measure {
            for i in 0..<1000 {
                opts.seed = i
                let _ = gen.line(x1: 0, y1: 0, x2: 100, y2: 100, options: opts)
            }
        }
    }
}
