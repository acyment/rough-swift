# RoughSwift Demo

Command-line demo that generates a PNG showcasing all RoughSwift shapes and fill styles.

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
