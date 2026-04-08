import CoreGraphics

// MARK: - Distance helpers

private func distanceSq(_ p1: CGPoint, _ p2: CGPoint) -> Double {
    return pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2)
}

private func distance(_ p1: CGPoint, _ p2: CGPoint) -> Double {
    return sqrt(distanceSq(p1, p2))
}

private func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
    return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

private func distanceToSegmentSq(_ p: CGPoint, _ v: CGPoint, _ w: CGPoint) -> Double {
    let l2 = distanceSq(v, w)
    if l2 == 0 { return distanceSq(p, v) }
    var t = ((p.x - v.x) * (w.x - v.x) + (p.y - v.y) * (w.y - v.y)) / l2
    t = max(0, min(1, t))
    return distanceSq(p, lerp(v, w, t))
}

// MARK: - Flatness check

private func flatness(_ points: [CGPoint], _ offset: Int) -> Double {
    let p1 = points[offset]
    let p2 = points[offset + 1]
    let p3 = points[offset + 2]
    let p4 = points[offset + 3]

    var ux = 3 * p2.x - 2 * p1.x - p4.x; ux *= ux
    var uy = 3 * p2.y - 2 * p1.y - p4.y; uy *= uy
    var vx = 3 * p3.x - 2 * p4.x - p1.x; vx *= vx
    var vy = 3 * p3.y - 2 * p4.y - p1.y; vy *= vy

    if ux < vx { ux = vx }
    if uy < vy { uy = vy }

    return ux + uy
}

// MARK: - Recursive bezier subdivision

private func getPointsOnBezierCurveWithSplitting(_ points: [CGPoint], _ offset: Int, _ tolerance: Double, _ outPoints: inout [CGPoint]) {
    if flatness(points, offset) < tolerance {
        let p0 = points[offset]
        if !outPoints.isEmpty {
            let d = distance(outPoints[outPoints.count - 1], p0)
            if d > 1 {
                outPoints.append(p0)
            }
        } else {
            outPoints.append(p0)
        }
        outPoints.append(points[offset + 3])
    } else {
        let t = 0.5
        let p1 = points[offset]
        let p2 = points[offset + 1]
        let p3 = points[offset + 2]
        let p4 = points[offset + 3]

        let q1 = lerp(p1, p2, t)
        let q2 = lerp(p2, p3, t)
        let q3 = lerp(p3, p4, t)
        let r1 = lerp(q1, q2, t)
        let r2 = lerp(q2, q3, t)
        let red = lerp(r1, r2, t)

        getPointsOnBezierCurveWithSplitting([p1, q1, r1, red], 0, tolerance, &outPoints)
        getPointsOnBezierCurveWithSplitting([red, r2, q3, p4], 0, tolerance, &outPoints)
    }
}

// MARK: - Public API

func pointsOnBezierCurves(_ points: [CGPoint], tolerance: Double = 0.15, distance: Double? = nil) -> [CGPoint] {
    var newPoints: [CGPoint] = []
    let numSegments = (points.count - 1) / 3
    for i in 0..<numSegments {
        let offset = i * 3
        getPointsOnBezierCurveWithSplitting(points, offset, tolerance, &newPoints)
    }
    if let d = distance, d > 0 {
        return simplifyPoints(newPoints, start: 0, end: newPoints.count, epsilon: d)
    }
    return newPoints
}

// MARK: - Simplify (Ramer-Douglas-Peucker)

func simplify(_ points: [CGPoint], distance: Double) -> [CGPoint] {
    if points.count < 2 { return points }
    return simplifyPoints(points, start: 0, end: points.count, epsilon: distance)
}

private func simplifyPoints(_ points: [CGPoint], start: Int, end: Int, epsilon: Double, outPoints: inout [CGPoint]) {
    if end - start < 2 {
        if !outPoints.isEmpty { return }
        if start < end { outPoints.append(points[start]) }
        return
    }
    let s = points[start]
    let e = points[end - 1]
    var maxDistSq: Double = 0
    var maxNdx = 1

    guard (start + 1) < (end - 1) else {
        if outPoints.isEmpty { outPoints.append(s) }
        outPoints.append(e)
        return
    }

    for i in (start + 1)..<(end - 1) {
        let dSq = distanceToSegmentSq(points[i], s, e)
        if dSq > maxDistSq {
            maxDistSq = dSq
            maxNdx = i
        }
    }

    if sqrt(maxDistSq) > epsilon {
        simplifyPoints(points, start: start, end: maxNdx + 1, epsilon: epsilon, outPoints: &outPoints)
        simplifyPoints(points, start: maxNdx, end: end, epsilon: epsilon, outPoints: &outPoints)
    } else {
        if outPoints.isEmpty {
            outPoints.append(s)
        }
        outPoints.append(e)
    }
}

private func simplifyPoints(_ points: [CGPoint], start: Int, end: Int, epsilon: Double) -> [CGPoint] {
    var out: [CGPoint] = []
    simplifyPoints(points, start: start, end: end, epsilon: epsilon, outPoints: &out)
    return out
}

// MARK: - Catmull-Rom to Bezier

func curveToBezier(_ pointsIn: [CGPoint], curveTightness: Double = 0) -> [CGPoint] {
    let len = pointsIn.count
    if len < 3 { return pointsIn }

    var out: [CGPoint] = []
    if len == 3 {
        out.append(pointsIn[0])
        out.append(pointsIn[1])
        out.append(pointsIn[2])
        out.append(pointsIn[2])
    } else {
        var points: [CGPoint] = []
        points.append(pointsIn[0])
        points.append(pointsIn[0])
        for i in 1..<pointsIn.count {
            points.append(pointsIn[i])
            if i == pointsIn.count - 1 {
                points.append(pointsIn[i])
            }
        }

        let s = 1 - curveTightness
        out.append(points[0])
        var i = 1
        while (i + 2) < points.count {
            let cv = points[i]
            let b1 = CGPoint(
                x: cv.x + (s * points[i + 1].x - s * points[i - 1].x) / 6,
                y: cv.y + (s * points[i + 1].y - s * points[i - 1].y) / 6
            )
            let b2 = CGPoint(
                x: points[i + 1].x + (s * points[i].x - s * points[i + 2].x) / 6,
                y: points[i + 1].y + (s * points[i].y - s * points[i + 2].y) / 6
            )
            let b3 = points[i + 1]
            out.append(b1)
            out.append(b2)
            out.append(b3)
            i += 1
        }
    }
    return out
}
