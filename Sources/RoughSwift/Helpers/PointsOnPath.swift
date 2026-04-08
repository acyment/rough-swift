import CoreGraphics

func pointsOnPath(_ path: String, tolerance: Double = 1, distance: Double? = nil) -> [[CGPoint]] {
    let segments = normalize(absolutize(parsePath(path)))

    var sets: [[CGPoint]] = []
    var currentPoints: [CGPoint] = []
    var start = CGPoint.zero
    var pendingCurve: [CGPoint] = []

    func appendPendingCurve() {
        if pendingCurve.count >= 4 {
            currentPoints.append(contentsOf: pointsOnBezierCurves(pendingCurve, tolerance: tolerance))
        }
        pendingCurve = []
    }

    func appendPendingPoints() {
        appendPendingCurve()
        if !currentPoints.isEmpty {
            sets.append(currentPoints)
            currentPoints = []
        }
    }

    for seg in segments {
        switch seg.key {
        case "M":
            appendPendingPoints()
            start = CGPoint(x: seg.data[0], y: seg.data[1])
            currentPoints.append(start)
        case "L":
            appendPendingCurve()
            currentPoints.append(CGPoint(x: seg.data[0], y: seg.data[1]))
        case "C":
            if pendingCurve.isEmpty {
                let lastPoint = currentPoints.isEmpty ? start : currentPoints[currentPoints.count - 1]
                pendingCurve.append(lastPoint)
            }
            pendingCurve.append(CGPoint(x: seg.data[0], y: seg.data[1]))
            pendingCurve.append(CGPoint(x: seg.data[2], y: seg.data[3]))
            pendingCurve.append(CGPoint(x: seg.data[4], y: seg.data[5]))
        case "Z":
            appendPendingCurve()
            currentPoints.append(start)
        default:
            break
        }
    }
    appendPendingPoints()

    guard let d = distance, d > 0 else { return sets }

    var out: [[CGPoint]] = []
    for set in sets {
        let simplified = simplify(set, distance: d)
        if !simplified.isEmpty {
            out.append(simplified)
        }
    }
    return out
}
