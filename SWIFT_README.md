# RoughSwift

**Native Swift migration of [Rough.js](https://roughjs.com)** — draw sketchy, hand-drawn shapes using Core Graphics on iOS/macOS.

This is a complete port of the JavaScript Rough.js library to Swift, maintaining API compatibility and algorithmic parity while leveraging native Core Graphics for rendering.

![Demo output showing all shapes and fill styles](DemoApp/demo_output.png)

## Features

- **Full Rough.js parity**: All 9 shape types and 7 fill styles from the original JavaScript library
- **API compatibility**: Same options, same behavior, same seed-based determinism
- **All 7 fill styles**: hachure, solid, zigzag, cross-hatch, dots, dashed, zigzag-line
- **Seeded PRNG for deterministic output**: Same seed produces identical drawings across platforms
- **Pure Core Graphics rendering**: No web views, native iOS/macOS performance
- **UIKit integration** via `RoughView` and `RoughLayer`
- **`Codable` support** for `Drawable`, `Options`, and all core types
- **Zero external dependencies**: Self-contained Swift package

## Installation

Add RoughSwift to your project via Swift Package Manager:

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/rough-stuff/rough-swift", from: "1.0.0")
]
```

Or in Xcode: File > Add Package Dependencies > paste the repository URL.

## Quick Start

### Using RoughGenerator + CGContextRenderer

```swift
import RoughSwift

let gen = RoughGenerator()
var opts = Options()
opts.seed = 42
opts.fill = "red"
opts.fillStyle = .hachure

// Generate a drawable (can be serialized, stored, etc.)
let rect = gen.rectangle(x: 10, y: 10, width: 200, height: 150, options: opts)

// Render to any CGContext
CGContextRenderer.draw(rect, in: context)
```

**JavaScript equivalent:**
```js
const rc = rough.canvas(canvas);
rc.rectangle(10, 10, 200, 150, { seed: 42, fill: 'red', fillStyle: 'hachure' });
```

### Using RoughRenderer (convenience)

```swift
let renderer = RoughRenderer()
var opts = Options()
opts.seed = 42
opts.fill = "blue"

// Generate + render in one call
renderer.rectangle(CGRect(x: 10, y: 10, width: 200, height: 150), options: opts, in: context)
renderer.ellipse(center: CGPoint(x: 150, y: 100), width: 120, height: 80, options: opts, in: context)
renderer.line(from: CGPoint(x: 10, y: 10), to: CGPoint(x: 200, y: 150), options: opts, in: context)
```

**JavaScript equivalent:**
```js
const rc = rough.canvas(canvas);
rc.rectangle(10, 10, 200, 150, { seed: 42, fill: 'blue' });
rc.ellipse(150, 100, 120, 80, { seed: 42, fill: 'blue' });
rc.line(10, 10, 200, 150, { seed: 42, fill: 'blue' });
```

### Using RoughView (UIKit)

```swift
let roughView = RoughView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
var opts = Options()
opts.seed = 42
opts.fill = "green"

roughView.rectangle(CGRect(x: 20, y: 20, width: 260, height: 200), options: opts)
roughView.circle(center: CGPoint(x: 150, y: 150), diameter: 100, options: opts)
view.addSubview(roughView)
```

**JavaScript equivalent:**
```js
const rc = rough.canvas(canvas);
rc.rectangle(20, 20, 260, 200, { seed: 42, fill: 'green' });
rc.circle(150, 150, 100, { seed: 42, fill: 'green' });
```

### Server-side / headless usage

`RoughGenerator` works without any UI framework — use it in Node-like server contexts:

```swift
let gen = RoughGenerator()
var opts = Options()
opts.seed = 42
let drawable = gen.rectangle(x: 0, y: 0, width: 100, height: 100, options: opts)
let paths = gen.toPaths(drawable) // Serialize to SVG path strings
```

**JavaScript equivalent:**
```js
const generator = rough.generator();
const drawable = generator.rectangle(0, 0, 100, 100, { seed: 42 });
const paths = generator.toPaths(drawable);
```

## Options Reference

**Migrated directly from Rough.js** — all options match the JavaScript API:

| Option               | Type        | Default    | Description                                       |
| -------------------- | ----------- | ---------- | ------------------------------------------------- |
| `seed`               | `Int`       | `0`        | Seed for deterministic randomness                 |
| `roughness`          | `Double`    | `1`        | How sketchy the drawing appears (0 = clean)       |
| `bowing`             | `Double`    | `1`        | Amount of line curvature                          |
| `stroke`             | `String`    | `"#000"`   | Stroke color (CSS-style: hex, named, or `"none"`) |
| `strokeWidth`        | `Double`    | `1`        | Stroke width                                      |
| `fill`               | `String?`   | `nil`      | Fill color (nil = no fill)                        |
| `fillStyle`          | `FillStyle` | `.hachure` | Fill pattern style                                |
| `fillWeight`         | `Double`    | `-1`       | Fill stroke weight (-1 = auto)                    |
| `hachureAngle`       | `Double`    | `-41`      | Angle of hachure lines (degrees)                  |
| `hachureGap`         | `Double`    | `-1`       | Gap between hachure lines (-1 = auto)             |
| `disableMultiStroke` | `Bool`      | `false`    | Disable the double-stroke sketch effect           |
| `preserveVertices`   | `Bool`      | `false`    | Don't randomize vertex positions                  |
| `curveTightness`     | `Double`    | `0`        | Catmull-Rom curve tightness (0-1)                 |

## Architecture

**Migrated from Rough.js architecture** with Swift-native rendering:

```
RoughGenerator          — Public API, produces Drawables
    |
    v
Renderer               — Core sketchy drawing algorithms
    |
    v
CGContextRenderer      — Maps operations to CGContext calls
    |
    v
RoughRenderer          — Convenience: generate + render
RoughView / RoughLayer — UIKit integration
```

## Thread Safety

- `RoughGenerator` is **not** thread-safe (mutable PRNG state). Create one per thread.
- `Drawable` is a value type — safe to pass across threads.
- `RoughView` and `RoughLayer` must be used on the main thread (UIKit requirement).

## Migration Notes

### From JavaScript to Swift

| JavaScript | Swift | Notes |
|------------|-------|-------|
| `rough.canvas(canvas)` | `RoughRenderer()` or `CGContextRenderer.draw()` | Same generator, different rendering |
| `rough.svg(svg)` | `gen.toPaths(drawable)` | Returns SVG path strings |
| `rough.generator()` | `RoughGenerator()` | Direct equivalent |
| `fill: null` | `fill: nil` | Optional String |
| `fillStyle: 'hachure'` | `fillStyle: .hachure` | Enum instead of string |
| `stroke: 'none'` | `stroke: "none"` | Same string value |

### Color Format

Both libraries accept:
- Hex strings: `"#FF0000"`, `"#F00"`
- Named colors: `"red"`, `"blue"`
- RGB/RGBA: `"rgb(255,0,0)"`, `"rgba(255,0,0,0.5)"`

### Coordinate System

**Important**: Swift uses `CGPoint`/`CGRect` instead of separate x/y/width/height parameters in some cases:

```swift
// JavaScript
rc.rectangle(10, 10, 200, 150) // x, y, width, height

// Swift - CGRect based
renderer.rectangle(CGRect(x: 10, y: 10, width: 200, height: 150))
```

## License

MIT
