import Foundation

struct Segment {
    var key: String
    var data: [Double]
}

private let PARAMS: [Character: Int] = [
    "A": 7, "a": 7, "C": 6, "c": 6, "H": 1, "h": 1, "L": 2, "l": 2,
    "M": 2, "m": 2, "Q": 4, "q": 4, "S": 4, "s": 4, "T": 2, "t": 2,
    "V": 1, "v": 1, "Z": 0, "z": 0,
]

// MARK: - Tokenizer

private enum TokenType { case command, number, eod }
private struct PathToken { let type: TokenType; let text: String }

private func tokenize(_ d: String) -> [PathToken] {
    var tokens: [PathToken] = []
    var remaining = d[d.startIndex...]

    while !remaining.isEmpty {
        // Skip whitespace and commas
        if let range = remaining.range(of: #"^[ \t\r\n,]+"#, options: .regularExpression) {
            remaining = remaining[range.upperBound...]
        }
        // Command
        else if let range = remaining.range(of: #"^[aAcChHlLmMqQsStTvVzZ]"#, options: .regularExpression) {
            tokens.append(PathToken(type: .command, text: String(remaining[range])))
            remaining = remaining[range.upperBound...]
        }
        // Number
        else if let range = remaining.range(of: #"^([-+]?[0-9]+(\.[0-9]*)?|[-+]?\.[0-9]+)([eE][-+]?[0-9]+)?"#, options: .regularExpression) {
            let text = String(remaining[range])
            if let val = Double(text) {
                tokens.append(PathToken(type: .number, text: "\(val)"))
            } else {
                tokens.append(PathToken(type: .number, text: text))
            }
            remaining = remaining[range.upperBound...]
        }
        else {
            return []
        }
    }
    tokens.append(PathToken(type: .eod, text: ""))
    return tokens
}

// MARK: - parsePath

private func paramCount(for mode: String) -> Int? {
    guard mode.count == 1, let ch = mode.first else { return nil }
    return PARAMS[ch]
}

func parsePath(_ d: String) -> [Segment] {
    var segments: [Segment] = []
    let tokens = tokenize(d)
    if tokens.isEmpty { return [] }

    var mode = "BOD"
    var index = 0

    func token() -> PathToken { return index < tokens.count ? tokens[index] : PathToken(type: .eod, text: "") }

    while token().type != .eod {
        var paramsCount = 0
        var params: [Double] = []

        if mode == "BOD" {
            if token().text == "M" || token().text == "m" {
                mode = token().text
                index += 1
                paramsCount = paramCount(for: mode) ?? 0
            } else {
                return parsePath("M0,0" + d)
            }
        } else if token().type == .number {
            paramsCount = paramCount(for: mode) ?? 0
        } else {
            mode = token().text
            index += 1
            paramsCount = paramCount(for: mode) ?? 0
        }

        if (index + paramsCount) < tokens.count {
            for i in index..<(index + paramsCount) {
                let numToken = tokens[i]
                if numToken.type == .number, let val = Double(numToken.text) {
                    params.append(val)
                } else {
                    return segments
                }
            }
            if paramCount(for: mode) != nil {
                segments.append(Segment(key: mode, data: params))
                index += paramsCount
                if mode == "M" { mode = "L" }
                if mode == "m" { mode = "l" }
            } else {
                return segments
            }
        } else {
            return segments
        }
    }
    return segments
}

// MARK: - absolutize

func absolutize(_ segments: [Segment]) -> [Segment] {
    var cx: Double = 0, cy: Double = 0
    var subx: Double = 0, suby: Double = 0
    var out: [Segment] = []

    for seg in segments {
        let key = seg.key
        let data = seg.data
        switch key {
        case "M":
            out.append(Segment(key: "M", data: data))
            cx = data[0]; cy = data[1]
            subx = cx; suby = cy
        case "m":
            cx += data[0]; cy += data[1]
            out.append(Segment(key: "M", data: [cx, cy]))
            subx = cx; suby = cy
        case "L":
            out.append(Segment(key: "L", data: data))
            cx = data[0]; cy = data[1]
        case "l":
            cx += data[0]; cy += data[1]
            out.append(Segment(key: "L", data: [cx, cy]))
        case "C":
            out.append(Segment(key: "C", data: data))
            cx = data[4]; cy = data[5]
        case "c":
            let newdata = data.enumerated().map { (i, d) in (i % 2 != 0) ? d + cy : d + cx }
            out.append(Segment(key: "C", data: newdata))
            cx = newdata[4]; cy = newdata[5]
        case "Q":
            out.append(Segment(key: "Q", data: data))
            cx = data[2]; cy = data[3]
        case "q":
            let newdata = data.enumerated().map { (i, d) in (i % 2 != 0) ? d + cy : d + cx }
            out.append(Segment(key: "Q", data: newdata))
            cx = newdata[2]; cy = newdata[3]
        case "A":
            out.append(Segment(key: "A", data: data))
            cx = data[5]; cy = data[6]
        case "a":
            cx += data[5]; cy += data[6]
            out.append(Segment(key: "A", data: [data[0], data[1], data[2], data[3], data[4], cx, cy]))
        case "H":
            out.append(Segment(key: "H", data: data))
            cx = data[0]
        case "h":
            cx += data[0]
            out.append(Segment(key: "H", data: [cx]))
        case "V":
            out.append(Segment(key: "V", data: data))
            cy = data[0]
        case "v":
            cy += data[0]
            out.append(Segment(key: "V", data: [cy]))
        case "S":
            out.append(Segment(key: "S", data: data))
            cx = data[2]; cy = data[3]
        case "s":
            let newdata = data.enumerated().map { (i, d) in (i % 2 != 0) ? d + cy : d + cx }
            out.append(Segment(key: "S", data: newdata))
            cx = newdata[2]; cy = newdata[3]
        case "T":
            out.append(Segment(key: "T", data: data))
            cx = data[0]; cy = data[1]
        case "t":
            cx += data[0]; cy += data[1]
            out.append(Segment(key: "T", data: [cx, cy]))
        case "Z", "z":
            out.append(Segment(key: "Z", data: []))
            cx = subx; cy = suby
        default:
            break
        }
    }
    return out
}

// MARK: - normalize

func normalize(_ segments: [Segment]) -> [Segment] {
    var out: [Segment] = []
    var lastType = ""
    var cx: Double = 0, cy: Double = 0
    var subx: Double = 0, suby: Double = 0
    var lcx: Double = 0, lcy: Double = 0

    for seg in segments {
        let key = seg.key
        let data = seg.data
        switch key {
        case "M":
            out.append(Segment(key: "M", data: data))
            cx = data[0]; cy = data[1]
            subx = cx; suby = cy
        case "C":
            out.append(Segment(key: "C", data: data))
            cx = data[4]; cy = data[5]
            lcx = data[2]; lcy = data[3]
        case "L":
            out.append(Segment(key: "L", data: data))
            cx = data[0]; cy = data[1]
        case "H":
            cx = data[0]
            out.append(Segment(key: "L", data: [cx, cy]))
        case "V":
            cy = data[0]
            out.append(Segment(key: "L", data: [cx, cy]))
        case "S":
            var cx1: Double, cy1: Double
            if lastType == "C" || lastType == "S" {
                cx1 = cx + (cx - lcx)
                cy1 = cy + (cy - lcy)
            } else {
                cx1 = cx; cy1 = cy
            }
            out.append(Segment(key: "C", data: [cx1, cy1] + data))
            lcx = data[0]; lcy = data[1]
            cx = data[2]; cy = data[3]
        case "T":
            let x = data[0], y = data[1]
            var x1: Double, y1: Double
            if lastType == "Q" || lastType == "T" {
                x1 = cx + (cx - lcx)
                y1 = cy + (cy - lcy)
            } else {
                x1 = cx; y1 = cy
            }
            let cx1 = cx + 2 * (x1 - cx) / 3
            let cy1 = cy + 2 * (y1 - cy) / 3
            let cx2 = x + 2 * (x1 - x) / 3
            let cy2 = y + 2 * (y1 - y) / 3
            out.append(Segment(key: "C", data: [cx1, cy1, cx2, cy2, x, y]))
            lcx = x1; lcy = y1
            cx = x; cy = y
        case "Q":
            let x1 = data[0], y1 = data[1], x = data[2], y = data[3]
            let cx1 = cx + 2 * (x1 - cx) / 3
            let cy1 = cy + 2 * (y1 - cy) / 3
            let cx2 = x + 2 * (x1 - x) / 3
            let cy2 = y + 2 * (y1 - y) / 3
            out.append(Segment(key: "C", data: [cx1, cy1, cx2, cy2, x, y]))
            lcx = x1; lcy = y1
            cx = x; cy = y
        case "A":
            let r1 = abs(data[0])
            let r2 = abs(data[1])
            let angle = data[2]
            let largeArcFlag = data[3]
            let sweepFlag = data[4]
            let x = data[5]
            let y = data[6]
            if r1 == 0 || r2 == 0 {
                out.append(Segment(key: "C", data: [cx, cy, x, y, x, y]))
                cx = x; cy = y
            } else {
                if cx != x || cy != y {
                    let curves = arcToCubicCurves(x1: cx, y1: cy, x2: x, y2: y, r1: r1, r2: r2, angle: angle, largeArcFlag: largeArcFlag, sweepFlag: sweepFlag)
                    for curve in curves {
                        out.append(Segment(key: "C", data: curve))
                    }
                    cx = x; cy = y
                }
            }
        case "Z":
            out.append(Segment(key: "Z", data: []))
            cx = subx; cy = suby
        default:
            break
        }
        lastType = key
    }
    return out
}

// MARK: - Arc to cubic conversion

private func degToRad(_ degrees: Double) -> Double {
    return (Double.pi * degrees) / 180
}

private func rotate(_ x: Double, _ y: Double, _ angleRad: Double) -> (Double, Double) {
    let X = x * cos(angleRad) - y * sin(angleRad)
    let Y = x * sin(angleRad) + y * cos(angleRad)
    return (X, Y)
}

private func arcToCubicCurves(x1: Double, y1: Double, x2: Double, y2: Double, r1: Double, r2: Double, angle: Double, largeArcFlag: Double, sweepFlag: Double, recursive: [Double]? = nil) -> [[Double]] {
    let angleRad = degToRad(angle)
    var params: [[Double]] = []

    var x1 = x1, y1 = y1, x2 = x2, y2 = y2
    var r1 = r1, r2 = r2
    var f1: Double = 0, f2: Double = 0, cx: Double = 0, cy: Double = 0

    if let rec = recursive {
        f1 = rec[0]; f2 = rec[1]; cx = rec[2]; cy = rec[3]
    } else {
        let rotated1 = rotate(x1, y1, -angleRad)
        x1 = rotated1.0; y1 = rotated1.1
        let rotated2 = rotate(x2, y2, -angleRad)
        x2 = rotated2.0; y2 = rotated2.1

        let x = (x1 - x2) / 2
        let y = (y1 - y2) / 2
        var h = (x * x) / (r1 * r1) + (y * y) / (r2 * r2)
        if h > 1 {
            h = sqrt(h)
            r1 = h * r1
            r2 = h * r2
        }

        let sign: Double = (largeArcFlag == sweepFlag) ? -1 : 1

        let r1Pow = r1 * r1
        let r2Pow = r2 * r2
        let left = r1Pow * r2Pow - r1Pow * y * y - r2Pow * x * x
        let right = r1Pow * y * y + r2Pow * x * x
        let k = sign * sqrt(abs(left / right))

        cx = k * r1 * y / r2 + (x1 + x2) / 2
        cy = k * -r2 * x / r1 + (y1 + y2) / 2

        // Match JS: parseFloat(((y1 - cy) / r2).toFixed(9))
        f1 = asin(Double(String(format: "%.9f", (y1 - cy) / r2))!)
        f2 = asin(Double(String(format: "%.9f", (y2 - cy) / r2))!)

        if x1 < cx { f1 = Double.pi - f1 }
        if x2 < cx { f2 = Double.pi - f2 }
        if f1 < 0 { f1 = CircleConstants.fullCircle + f1 }
        if f2 < 0 { f2 = CircleConstants.fullCircle + f2 }
        if sweepFlag != 0 && f1 > f2 { f1 = f1 - CircleConstants.fullCircle }
        if sweepFlag == 0 && f2 > f1 { f2 = f2 - CircleConstants.fullCircle }
    }

    var df = f2 - f1
    if abs(df) > (Double.pi * 120 / 180) {
        let f2old = f2
        let x2old = x2
        let y2old = y2
        if sweepFlag != 0 && f2 > f1 {
            f2 = f1 + (Double.pi * 120 / 180)
        } else {
            f2 = f1 - (Double.pi * 120 / 180)
        }
        x2 = cx + r1 * cos(f2)
        y2 = cy + r2 * sin(f2)
        params = arcToCubicCurves(x1: x2, y1: y2, x2: x2old, y2: y2old, r1: r1, r2: r2, angle: angle, largeArcFlag: 0, sweepFlag: sweepFlag, recursive: [f2, f2old, cx, cy])
    }

    df = f2 - f1
    let c1 = cos(f1), s1 = sin(f1)
    let c2 = cos(f2), s2 = sin(f2)
    let t = tan(df / 4)
    let hx = 4 / 3 * r1 * t
    let hy = 4 / 3 * r2 * t

    let m1 = [x1, y1]
    var m2 = [x1 + hx * s1, y1 - hy * c1]
    let m3 = [x2 + hx * s2, y2 - hy * c2]
    let m4 = [x2, y2]

    m2[0] = 2 * m1[0] - m2[0]
    m2[1] = 2 * m1[1] - m2[1]

    if recursive != nil {
        return [m2, m3, m4] + params
    } else {
        params = [m2, m3, m4] + params
        var curves: [[Double]] = []
        var i = 0
        while i < params.count {
            let r1 = rotate(params[i][0], params[i][1], angleRad)
            let r2 = rotate(params[i + 1][0], params[i + 1][1], angleRad)
            let r3 = rotate(params[i + 2][0], params[i + 2][1], angleRad)
            curves.append([r1.0, r1.1, r2.0, r2.1, r3.0, r3.1])
            i += 3
        }
        return curves
    }
}
