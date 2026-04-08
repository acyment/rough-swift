import CoreGraphics

// MARK: - Rotation helpers

private func rotatePoints(_ points: inout [CGPoint], center: CGPoint, degrees: Double) {
    let angle = (Double.pi / 180) * degrees
    let cosA = cos(angle)
    let sinA = sin(angle)
    for i in 0..<points.count {
        let x = points[i].x - center.x
        let y = points[i].y - center.y
        points[i] = CGPoint(x: x * cosA - y * sinA + center.x,
                            y: x * sinA + y * cosA + center.y)
    }
}

private func rotateLines(_ lines: inout [(CGPoint, CGPoint)], center: CGPoint, degrees: Double) {
    let angle = (Double.pi / 180) * degrees
    let cosA = cos(angle)
    let sinA = sin(angle)
    for i in 0..<lines.count {
        let x0 = lines[i].0.x - center.x
        let y0 = lines[i].0.y - center.y
        let x1 = lines[i].1.x - center.x
        let y1 = lines[i].1.y - center.y
        lines[i] = (
            CGPoint(x: x0 * cosA - y0 * sinA + center.x, y: x0 * sinA + y0 * cosA + center.y),
            CGPoint(x: x1 * cosA - y1 * sinA + center.x, y: x1 * sinA + y1 * cosA + center.y)
        )
    }
}

// MARK: - Edge table entry

private struct Edge {
    var ymin: Double
    var ymax: Double
    var x: Double
    var islope: Double
}

// MARK: - Main API

func hachureLines(polygons: [[CGPoint]], gap: Double, angle: Double, stepOffset: Double = 1) -> [(CGPoint, CGPoint)] {
    let gap = max(gap, 0.1)
    var mutablePolygons = polygons
    let center = CGPoint.zero

    if angle != 0 {
        for i in 0..<mutablePolygons.count {
            rotatePoints(&mutablePolygons[i], center: center, degrees: angle)
        }
    }

    var lines = straightHachureLines(mutablePolygons, gap: gap, stepOffset: stepOffset)

    if angle != 0 {
        for i in 0..<mutablePolygons.count {
            rotatePoints(&mutablePolygons[i], center: center, degrees: -angle)
        }
        rotateLines(&lines, center: center, degrees: -angle)
    }

    return lines
}

private func straightHachureLines(_ polygons: [[CGPoint]], gap: Double, stepOffset: Double) -> [(CGPoint, CGPoint)] {
    var vertexArray: [[CGPoint]] = []
    for polygon in polygons {
        var vertices = polygon
        if vertices.count < 2 { continue }
        if vertices.first! != vertices.last! {
            vertices.append(vertices[0])
        }
        if vertices.count > 2 {
            vertexArray.append(vertices)
        }
    }

    var lines: [(CGPoint, CGPoint)] = []
    let gap = max(gap, 0.1)

    // Build edge table
    var edges: [Edge] = []
    for vertices in vertexArray {
        for i in 0..<(vertices.count - 1) {
            let p1 = vertices[i]
            let p2 = vertices[i + 1]
            if p1.y != p2.y {
                let ymin = min(p1.y, p2.y)
                edges.append(Edge(
                    ymin: ymin,
                    ymax: max(p1.y, p2.y),
                    x: ymin == p1.y ? p1.x : p2.x,
                    islope: (p2.x - p1.x) / (p2.y - p1.y)
                ))
            }
        }
    }

    edges.sort { e1, e2 in
        if e1.ymin != e2.ymin { return e1.ymin < e2.ymin }
        if e1.x != e2.x { return e1.x < e2.x }
        if e1.ymax == e2.ymax { return false }
        return (e1.ymax - e2.ymax) / abs(e1.ymax - e2.ymax) < 0
    }

    if edges.isEmpty { return lines }

    // Scanline sweep
    struct ActiveEdge {
        var s: Double
        var edge: Edge
    }

    var activeEdges: [ActiveEdge] = []
    var y = edges[0].ymin
    var iteration = 0

    while !activeEdges.isEmpty || !edges.isEmpty {
        if !edges.isEmpty {
            var ix = -1
            for i in 0..<edges.count {
                if edges[i].ymin > y { break }
                ix = i
            }
            if ix >= 0 {
                let removed = Array(edges[0...ix])
                edges.removeFirst(ix + 1)
                for edge in removed {
                    activeEdges.append(ActiveEdge(s: y, edge: edge))
                }
            }
        }

        activeEdges.removeAll { $0.edge.ymax <= y }

        activeEdges.sort { ae1, ae2 in
            if ae1.edge.x == ae2.edge.x { return false }
            return ae1.edge.x < ae2.edge.x
        }

        if (stepOffset != 1) || (iteration % Int(gap) == 0) {
            if activeEdges.count > 1 {
                var i = 0
                while i < activeEdges.count {
                    let nexti = i + 1
                    if nexti >= activeEdges.count { break }
                    let ce = activeEdges[i].edge
                    let ne = activeEdges[nexti].edge
                    lines.append((
                        CGPoint(x: ce.x.rounded(), y: y),
                        CGPoint(x: ne.x.rounded(), y: y)
                    ))
                    i += 2
                }
            }
        }

        y += stepOffset
        for i in 0..<activeEdges.count {
            activeEdges[i].edge.x += stepOffset * activeEdges[i].edge.islope
        }
        iteration += 1
    }

    return lines
}
