# RoughSwift Engineering Backlog

**Migration of [Rough.js](https://roughjs.com) to native Swift/iOS using Core Graphics**

This project migrates the entire Rough.js JavaScript library to Swift, maintaining algorithmic parity and API compatibility while leveraging native Core Graphics rendering.

---

## Migration Status: Complete

All core functionality has been migrated from JavaScript to Swift:
- ✅ All 9 shape types (line, rectangle, ellipse, circle, polygon, arc, curve, linearPath, SVG path)
- ✅ All 7 fill styles (hachure, solid, zigzag, cross-hatch, dots, dashed, zigzag-line)
- ✅ Seeded PRNG with cross-platform determinism
- ✅ External dependencies ported (path-data-parser, points-on-curve, hachure-fill)
- ✅ Core Graphics renderer
- ✅ UIKit integration (RoughView, RoughLayer)
- ✅ Comprehensive test suite

---

## Original Migration Slices

The project was organized into 9 migration slices. All slices are now complete.

## Original Migration Slices

The project was organized into 9 migration slices. All slices are now complete.

### Slice 1: SPM Scaffold + Core Types + PRNG

Foundation that everything else depends on. No visual output yet.

### 1.1 SPM project scaffold [S]

Create `Package.swift` with:
- `name: "RoughSwift"`, platform `.iOS(.v14)`
- Library product `RoughSwift`, test target `RoughSwiftTests`
- No external dependencies

**Acceptance Criteria**:
- `swift build` succeeds with zero warnings
- `swift test` runs (even with no tests yet)
- Directory structure: `Sources/RoughSwift/`, `Tests/RoughSwiftTests/`

### 1.2 Core type definitions [S]

Port from `src/core.ts` and `src/geometry.ts`:

| TypeScript | Swift |
|-----------|-------|
| `Point = [number, number]` | `typealias Point = CGPoint` |
| `Line = [Point, Point]` | `typealias Line = (CGPoint, CGPoint)` |
| `OpType` | `enum OpType: String { case move, lineTo, bcurveTo }` |
| `OpSetType` | `enum OpSetType: String { case path, fillPath, fillSketch }` |
| `Op` | `struct Op { let op: OpType; var data: [CGFloat] }` |
| `OpSet` | `struct OpSet { var type: OpSetType; var ops: [Op]; var size: CGPoint?; var path: String? }` |
| `Drawable` | `struct Drawable { let shape: String; let options: ResolvedOptions; var sets: [OpSet] }` |
| `Options` | struct with all-optional properties, `UIColor` for colors |
| `ResolvedOptions` | struct with non-optional properties + `static let defaults` |
| `fillStyle: string` | `enum FillStyle { case hachure, crossHatch, zigzag, zigzagLine, dots, dashed, solid }` |

**Acceptance Criteria**:
- All types compile
- `ResolvedOptions.defaults` matches JS defaults exactly
- `FillStyle` raw values map to JS string names
- `lineLength()` helper implemented using `hypot()`

### 1.3 Seeded PRNG [S]

Port from `src/math.ts`. JS uses `Math.imul(48271, seed) & (2^31 - 1)`.

**Acceptance Criteria**:
- Given seed `12345`, produces the same sequence as JS version
- `randomSeed()` returns values in `[0, 2^31)`
- `next()` returns values in `(0, 1]`
- Seed=0 works correctly (does NOT fall back to system random)

### 1.4 Unit tests for PRNG determinism [S]

Record expected output from JS PRNG for seeds `0, 1, 12345, 2147483647` (first 20 values each). Assert exact match in Swift.

**Acceptance Criteria**:
- All 4 seed sequences match JS output to at least 10 decimal places

---

### Slice 2: Core Renderer — The Sketchy Line Algorithm

**Status: Complete** — Migrated from `src/renderer.ts` (534 lines)

### 2.1 Helper functions and single-line algorithm [M]

Port `random()`, `_offset()`, `_offsetOpt()`, `cloneOptionsAlterSeed()`, `_line()`, `_doubleLine()`.

**Acceptance Criteria**:
- `_doubleLine()` with known seed produces ops matching JS output
- Roughness gain model correct: short lines -> full roughness, long lines -> dampened
- `preserveVertices: true` -> no randomization at endpoints

### 2.2 Linear path, rectangle, polygon [M]

Port: `line()`, `linearPath()`, `polygon()`, `rectangle()`.

**Acceptance Criteria**:
- Rectangle produces 4 line segments (8 with double-stroke)
- Polygon closes properly (last -> first)
- Empty and 2-point degenerate cases handled

### 2.3 Curve algorithm [M]

Port `_curveWithOffset()`, `_curve()` (Catmull-Rom to Bezier), `curve()`.

**Acceptance Criteria**:
- 4+ points produce smooth bezier ops
- Multi-segment curves concatenate correctly
- `curveTightness` affects control point spacing

### 2.4 Ellipse algorithm [L]

Port `generateEllipseParams()`, `_computeEllipsePoints()`, `ellipseWithParams()`, `ellipse()`.

**Acceptance Criteria**:
- `roughness: 0` -> clean ellipse approximation
- `roughness: 1` -> visibly sketchy
- `estimatedPoints` usable as fill polygon

### 2.5 Arc algorithm [M]

Port `_arc()`, `arc()` with angle normalization.

**Acceptance Criteria**:
- Arc 0->PI produces semicircle
- Closed arc adds center-to-endpoint lines
- Negative start angles wrapped correctly

### 2.6 Bezier and SVG path rendering [M]

Port `_bezierTo()` and `svgPath()`.

**Acceptance Criteria**:
- Simple SVG path "M 10 10 L 100 100" -> sketchy line
- Cubic bezier paths render correctly

### 2.7 Solid fill polygon [S]

Port `solidFillPolygon()`.

**Acceptance Criteria**:
- Produces `fillPath` type OpSet
- Vertices offset by `maxRandomnessOffset`

---

### Slice 3: External Dependencies Migration

### 3.1 SVG path data parser [M]

Port `path-data-parser`: `parsePath()`, `absolutize()`, `normalize()`.

**Acceptance Criteria**:
- All SVG path commands supported (M, L, H, V, C, S, Q, T, A, Z + lowercase)
- `normalize()` reduces to M/L/C/Z only
- Arc commands converted to cubic beziers

### 3.2 Points on Bezier curves [M]

Port `points-on-curve`: flatness check, recursive subdivision, Ramer-Douglas-Peucker simplification, `curveToBezier()`.

**Acceptance Criteria**:
- Straight-line bezier -> 2 points
- Curved bezier -> many subdivided points
- Simplify reduces point count

### 3.3 Points on SVG path [S]

Port `points-on-path`: parse -> normalize -> sample -> simplify. Returns `[[CGPoint]]`.

**Acceptance Criteria**:
- Line path -> 2 points per subpath
- Multiple M commands -> separate subpath arrays

### 3.4 Scanline hachure algorithm [M]

Port `hachure-fill`: edge table, scanline sweep, active edge list.

**Acceptance Criteria**:
- Square + angle 0 -> horizontal parallel lines
- Non-convex polygon clips correctly
- Gap controls spacing

---

### Slice 4: Fill Pattern System

**Status: Complete** — All pattern fillers migrated

### 4.1 PatternFiller protocol and RenderHelper [S]
### 4.2 Filler factory [S]
### 4.3 HachureFiller [S]
### 4.4 HatchFiller (cross-hatch) [S]
### 4.5 ZigZagFiller [S]
### 4.6 ZigZagLineFiller [S]
### 4.7 DashedFiller [S]
### 4.8 DotFiller [S]

---

### Slice 5: Generator — Public API

**Status: Complete** — Migrated from `src/generator.ts` (311 lines)

### 5.1 RoughGenerator with options resolution [S]
### 5.2 Basic shape methods [M]
### 5.3 SVG path method [M]
### 5.4 Serialization methods [S]

---

### Slice 6: Core Graphics Renderer

**Status: Complete** — Maps `Op` sequences to `CGContext` drawing calls

### 6.1 CGContext drawing bridge [M]
### 6.2 RoughRenderer convenience class [S]

---

### Slice 7: UIKit Integration

**Status: Complete** — UIView and CALayer subclasses for iOS

### 7.1 RoughView UIView subclass [M]
### 7.2 RoughLayer CALayer subclass [S]

---

### Slice 8: Testing and Demo App

**Status: Complete** — Cross-platform determinism tests, snapshot tests, and demo app

### 8.1 Cross-platform determinism tests [M]
### 8.2 Snapshot/visual regression tests [M]
### 8.3 Demo app [M]
### 8.4 Edge case and stress tests [S]

---

### Slice 9: Polish, Documentation, API Refinement

**Status: Complete** — Public API finalized, documentation written

### 9.1 Public API surface review [S]
### 9.2 Documentation [M]
### 9.3 Performance optimization [S]
### 9.4 Thread safety documentation [S]

---

## Dependency Map

Shows migration dependencies (all complete):

```
Slice 1 (Types + PRNG)
    |
    +---> Slice 2 (Renderer) --------+
    |         |                       |
    |         v                       v
    +---> Slice 3 (Dependencies) --> Slice 4 (Fillers)
              |                       |
              v                       v
          Slice 5 (Generator) <-------+
              |
              v
          Slice 6 (CG Renderer)
              |
              v
          Slice 7 (UIKit)
              |
              v
          Slice 8 (Testing + Demo)
              |
              v
          Slice 9 (Polish)
```

## Migration Effort Summary

| Slice | Description | Items | S | M | L | Status |
|-------|-------------|-------|---|---|---|--------|
| 1 | SPM + Types + PRNG | 4 | 4 | 0 | 0 | **Complete** |
| 2 | Core Renderer | 7 | 1 | 4 | 2 | **Complete** |
| 3 | External Dependencies | 4 | 1 | 3 | 0 | **Complete** |
| 4 | Fill System | 8 | 8 | 0 | 0 | **Complete** |
| 5 | Generator API | 4 | 2 | 2 | 0 | **Complete** |
| 6 | CG Renderer | 2 | 1 | 1 | 0 | **Complete** |
| 7 | UIKit Integration | 2 | 1 | 1 | 0 | **Complete** |
| 8 | Testing + Demo | 4 | 1 | 3 | 0 | **Complete** |
| 9 | Polish + Docs | 4 | 3 | 1 | 0 | **Complete** |
| **Total** | | **39** | **22** | **15** | **2** | **✅ Migration Complete** |

---

## Post-Migration Refactoring Opportunities

High-ROI code improvements identified after the initial migration from JavaScript.

### 1. Extract Magic Numbers to Constants [S]

Multiple files contain unexplained numeric literals:
- `Renderer.swift:67-72` - Line length thresholds (200, 500) and magic formula `(-0.0016668) * length + 1.233334`
- `Renderer.swift:81` - `0.2` divergePoint base value
- `Renderer.swift:339` - `Double.pi * 2` appears 20+ times (should be a constant)
- `ZigZagFiller.swift:12-13` - `0.5` multiplier for zigzag calculation
- `DashedFiller.swift:16-17` - Repeated gap calculation logic

**Acceptance Criteria**:
- All magic numbers extracted to named constants
- Constants grouped logically by context (e.g., `LineThresholds`, `DivergePoint`)
- No behavioral changes (pure refactoring)

---

### 2. Consolidate Filler Helper Instantiation [S]

**5 filler classes** (`DashedFiller`, `DotFiller`, `ZigZagLineFiller`, etc.) duplicate the same `helper: RenderHelper` property and `init(helper:)` constructor.

**Acceptance Criteria**:
- Extract base class `PatternFillerBase` with shared `helper` property
- All 5 fillers inherit from base
- No behavioral changes

---

### 3. Extract Repeated Line Swap Logic [S]

`DashedFiller.swift:26-28` and `ZigZagLineFiller.swift:25-28` both contain identical point-swapping logic:
```swift
if p1.x > p2.x {
    p1 = line.1
    p2 = line.0
}
```

**Acceptance Criteria**:
- Extract helper function `normalizeLine()` in `Geometry.swift`
- Replace both occurrences with helper call
- No behavioral changes

---

### 4. Refactor Options Resolution [M]

`RoughGenerator.swift:37-65` contains 28 nearly-identical lines for optional unwrapping.

**Acceptance Criteria**:
- Use reflection, keypaths, or dictionary mapping to reduce duplication
- Maintain same API and behavior
- Consider `@dynamicMemberLookup` or property wrappers

---

### 5. Extract Common Gap Calculation [S]

Multiple fillers compute `gap = o.hachureGap < 0 ? (o.strokeWidth * 4) : o.hachureGap`. Extract to `ResolvedOptions` computed property.

**Acceptance Criteria**:
- Add computed property `effectiveHachureGap` to `ResolvedOptions`
- Replace all occurrences in fillers
- No behavioral changes

---

### 6. PathDataParser: Extract Case Handlers [M]

`absolutize()` and `normalize()` functions in `PathDataParser.swift` have 20+ case statements each.

**Acceptance Criteria**:
- Extract individual case handlers to private methods
- Use a mapping dictionary or strategy pattern where appropriate
- Maintain performance (avoid excess allocations)

---

### 7. Renderer: Extract Coordinate Offset Pattern [S]

Repeated pattern in `Renderer.swift:105-122` - coordinate offset calculations with ternary operators.

**Acceptance Criteria**:
- Extract helper for offset application
- Simplify coordinate calculation logic
- No behavioral changes

---

### 8. DemoApp Hardcoded Coordinates [S]

`DemoApp/Sources/main.swift` has dozens of hardcoded magic coordinates for layout.

**Acceptance Criteria**:
- Extract layout configuration struct with named constants
- Separate layout logic from drawing logic
- Easier to modify demo layout

---

## Refactoring Effort Summary

| Refactor | Description | Size | Status |
|----------|-------------|------|--------|
| 1 | Magic Numbers | S | **Completed** |
| 2 | Filler Base Class | S | **Completed** |
| 3 | Line Swap Logic | S | **Completed** |
| 4 | Options Resolution | M | **Completed** |
| 5 | Gap Calculation | S | Not Started |
| 6 | Path Parser Cases | M | Not Started |
| 7 | Offset Pattern | S | Not Started |
| 8 | Demo Coordinates | S | Not Started |

---

## Migration Principles

When migrating from JavaScript to Swift, we followed these principles:

1. **Algorithmic parity**: Same mathematical operations, same output for same seed
2. **API compatibility**: Option names and behavior match the JS original
3. **Swift idioms**: Use value types, enums, and strong typing where JS uses objects and strings
4. **Native performance**: Leverage Core Graphics instead of Canvas/SVG abstraction
5. **Zero dependencies**: All npm dependencies ported to native Swift
6. **Determinism**: Cross-platform reproducibility with seeded PRNG

