# RoughSwift Demo

Command-line demo showcasing the RoughSwift migration from JavaScript to Swift.

This demo generates a PNG (800x1200) displaying all RoughSwift shapes and fill styles, demonstrating that the Swift port produces identical results to the original Rough.js library when using the same seed values.

## Running

```bash
cd DemoApp
swift run
```

This produces `demo_output.png` (800x1200) in the current directory.

## What it renders

**Row 1 — Basic shapes:** line, rectangle, ellipse, circle

**Row 2 — More shapes:** polygon (triangle), arc, curve, SVG path

**Rows 3-4 — All 7 fill styles** on rectangles: hachure, solid, zigzag, cross-hatch, dots, dashed, zigzag-line

## Migration Verification

This demo serves as a visual regression test for the migration. Each shape rendered in Swift should match the JavaScript original when using the same:
- Seed value
- Shape dimensions
- Options (roughness, bowing, fillStyle, etc.)

See `demo_output.png` for the reference output.

## Using RoughSwift in your own iOS app

The demo uses a headless `CGContext` for PNG output. In an iOS app you'd use `RoughView` instead:

```swift
import RoughSwift

let roughView = RoughView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
var opts = Options()
opts.seed = 42
opts.fill = "red"
roughView.rectangle(CGRect(x: 20, y: 20, width: 260, height: 200), options: opts)
view.addSubview(roughView)
```

**JavaScript equivalent:**
```js
const rc = rough.canvas(canvas);
rc.rectangle(20, 20, 260, 200, { seed: 42, fill: 'red' });
```

For complete API documentation, see [SWIFT_README.md](../SWIFT_README.md).
