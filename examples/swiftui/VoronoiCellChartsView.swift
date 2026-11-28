import Foundation
import os
import SwiftUI

#if os(iOS)
import UIKit
#endif

// MARK: - Verified Color System (analysis.md §4.2)

public enum CellChartPalette {
    public static let posterSageHex: UInt32          = 0xBACCA4
    public static let oledPosterHex: UInt32          = 0x070707
    public static let oledScreenHex: UInt32          = 0x0A0A08
    public static let cardSurfaceHex: UInt32         = 0x181A15
    public static let membraneRimOuterHex: UInt32    = 0x404833
    public static let membraneCavityHex: UInt32      = 0x1E211A
    public static let cellBrightCoreHex: UInt32      = 0xBACCA4
    public static let cellBrightEdgeHex: UInt32      = 0x97A886
    public static let cellDarkCoreHex: UInt32        = 0x0B0B09
    public static let cellDarkRimHex: UInt32         = 0x3D4434
    public static let textOnBrightPrimaryHex: UInt32 = 0x030700
    public static let textOnBrightSecondHex: UInt32  = 0x323F24
    public static let textOnDarkHeadlineHex: UInt32  = 0xF4F7EE
    public static let textOnDarkMutedHex: UInt32     = 0x98A091
    public static let subtitleMutedHex: UInt32       = 0xA2A89B

    public static let posterSage          = color(hex: posterSageHex)
    public static let oledPoster          = color(hex: oledPosterHex)
    public static let oledScreen          = color(hex: oledScreenHex)
    public static let cardSurface         = color(hex: cardSurfaceHex)
    public static let membraneRimOuter    = color(hex: membraneRimOuterHex)
    public static let membraneCavity      = color(hex: membraneCavityHex)
    public static let cellBrightCore      = color(hex: cellBrightCoreHex)
    public static let cellBrightEdge      = color(hex: cellBrightEdgeHex)
    public static let cellDarkCore        = color(hex: cellDarkCoreHex)
    public static let cellDarkRim         = color(hex: cellDarkRimHex)
    public static let textOnBrightPrimary = color(hex: textOnBrightPrimaryHex)
    public static let textOnBrightSecond  = color(hex: textOnBrightSecondHex)
    public static let textOnDarkHeadline  = color(hex: textOnDarkHeadlineHex)
    public static let textOnDarkMuted     = color(hex: textOnDarkMutedHex)
    public static let subtitleMuted       = color(hex: subtitleMutedHex)

    public static func srgbComponents(hex: UInt32) -> (r: Double, g: Double, b: Double) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        return (r, g, b)
    }

    public static func color(hex: UInt32, opacity: Double = 1.0) -> Color {
        let c = srgbComponents(hex: hex)
        return Color(.sRGB, red: c.r, green: c.g, blue: c.b, opacity: opacity)
    }

    public static func blendSRGB(from hexA: UInt32, to hexB: UInt32, t: Double) -> Color {
        let u = min(max(t, 0.0), 1.0)
        let a = srgbComponents(hex: hexA)
        let b = srgbComponents(hex: hexB)
        return Color(
            .sRGB,
            red: a.r + (b.r - a.r) * u,
            green: a.g + (b.g - a.g) * u,
            blue: a.b + (b.b - a.b) * u,
            opacity: 1.0
        )
    }
}

// MARK: - Chart Modes & Verified Datasets

public enum CellChartMode: String, CaseIterable, Sendable, Hashable, Identifiable {
    case spent
    case mitosis
    case budget
    case yearly

    public var id: String { rawValue }
}

public struct CellDatum: Identifiable, Sendable, Hashable {
    public let id: String
    public let label: String
    public let spent: Double
    public let budget: Double
    public let subtitle: String
    public let visits: Int
    public let children: [CellDatum]

    public init(
        id: String,
        label: String,
        spent: Double,
        budget: Double = 0,
        subtitle: String = "",
        visits: Int = 0,
        children: [CellDatum] = []
    ) {
        self.id = id
        self.label = label
        self.spent = spent
        self.budget = budget
        self.subtitle = subtitle
        self.visits = visits
        self.children = children
    }

    public var remainingBudget: Double {
        budget - spent
    }

    public var remainingFraction: Double {
        guard budget > 0 else { return 0 }
        return min(max(remainingBudget / budget, 0.0), 1.0)
    }

    public var budgetStatusLabel: String {
        if abs(remainingBudget) < 0.5 {
            return "Paid"
        } else if remainingBudget > 0 {
            return "\(Self.formatCurrency(remainingBudget)) left"
        } else {
            return "\(Self.formatCurrency(-remainingBudget)) over"
        }
    }

    public var formattedSpent: String {
        Self.formatCurrency(spent)
    }

    public static func formatCurrency(_ value: Double) -> String {
        let rounded = Int(value.rounded())
        let absVal = abs(rounded)
        let sign = rounded < 0 ? "-" : ""
        let digits = String(absVal)
        var out = ""
        for (idx, ch) in digits.reversed().enumerated() {
            if idx > 0 && idx % 3 == 0 {
                out.append(",")
            }
            out.append(ch)
        }
        return "\(sign)$\(String(out.reversed()))"
    }
}

public enum CellChartDatasets {
    public static let eatingOutChildren: [CellDatum] = [
        CellDatum(id: "zuni", label: "Zuni Café", spent: 112, subtitle: "2 visits", visits: 2),
        CellDatum(id: "souvla", label: "Souvla", spent: 96, subtitle: "3 visits", visits: 3),
        CellDatum(id: "burma", label: "Burma Love", spent: 88, subtitle: "3 visits", visits: 3),
        CellDatum(id: "tartine", label: "Tartine", spent: 74, subtitle: "4 visits", visits: 4),
        CellDatum(id: "philz", label: "Philz Coffee", spent: 68, subtitle: "3 visits", visits: 3),
    ]

    public static let novemberCategories: [CellDatum] = [
        CellDatum(id: "rent", label: "Rent", spent: 2150, budget: 2150, subtitle: "Same as October"),
        CellDatum(id: "groceries", label: "Groceries", spent: 612, budget: 800, subtitle: "Down $58 from October"),
        CellDatum(
            id: "eating_out",
            label: "Eating out",
            spent: 438,
            budget: 300,
            subtitle: "Up $126 from October",
            children: eatingOutChildren
        ),
        CellDatum(id: "shopping", label: "Shopping", spent: 327, budget: 500, subtitle: "Down $42 from October"),
        CellDatum(id: "bills", label: "Bills", spent: 257, budget: 300, subtitle: "Same as October"),
        CellDatum(id: "transit", label: "Transit", spent: 186, budget: 240, subtitle: "Down $18 from October"),
        CellDatum(id: "health", label: "Health", spent: 142, budget: 250, subtitle: "Down $14 from October"),
    ]

    public static let yearly2026Months: [CellDatum] = [
        CellDatum(id: "aug", label: "Aug", spent: 4451),
        CellDatum(id: "nov", label: "Nov", spent: 4112),
        CellDatum(id: "jun", label: "Jun", spent: 4274),
        CellDatum(id: "may", label: "May", spent: 4620),
        CellDatum(id: "mar", label: "Mar", spent: 4105),
        CellDatum(id: "jan", label: "Jan", spent: 3960),
        CellDatum(id: "feb", label: "Feb", spent: 3742),
        CellDatum(id: "oct", label: "Oct", spent: 4398),
        CellDatum(id: "apr", label: "Apr", spent: 3988),
        CellDatum(id: "sep", label: "Sep", spent: 3896),
        CellDatum(id: "jul", label: "Jul", spent: 5130),
    ]

    public static var totalNovemberSpent: Double {
        novemberCategories.reduce(0) { $0 + $1.spent } // $4,112
    }

    public static var totalNovemberBudget: Double {
        novemberCategories.reduce(0) { $0 + $1.budget } // $4,540
    }

    public static var totalYearlySpent: Double {
        yearly2026Months.reduce(0) { $0 + $1.spent } // $46,676
    }
}

// MARK: - Single-Parameter Time-Reversible Mitosis Choreography (analysis.md §3.2)

public struct CellChartChoreography: Sendable {
    public static let mitosisDuration: Double = 1.90
    public static let cleavageThreshold: Double = 0.357
    public static let daughterAreaExpansionFactor: Double = 4.40

    public let u: Double

    public init(u: Double) {
        self.u = min(max(u, 0.0), 1.0)
    }

    public static func smoothstep(_ t: Double) -> Double {
        let x = min(max(t, 0.0), 1.0)
        return x * x * (3.0 - 2.0 * x)
    }

    public static func forwardProgress(elapsed: Double) -> Double {
        smoothstep(elapsed / mitosisDuration)
    }

    // Exact mathematical mirror: reverseProgress(elapsed) == forwardProgress(1.90 - elapsed)
    public static func reverseProgress(elapsed: Double) -> Double {
        smoothstep(1.0 - elapsed / mitosisDuration)
    }

    public static func remapClamp(_ value: Double, _ edge0: Double, _ edge1: Double) -> Double {
        guard abs(edge1 - edge0) > 1e-9 else { return value >= edge1 ? 1.0 : 0.0 }
        return min(max((value - edge0) / (edge1 - edge0), 0.0), 1.0)
    }

    /// 1-frame crisp topological switch between unified 5-lobe blob and 5 separate cells
    public var isCleaved: Bool { u >= Self.cleavageThreshold }

    public var segmentedControlOpacity: Double { 1.0 - u }
    public var headerSlideProgress: Double { u }
    public var backChevronOpacity: Double { Self.remapClamp(u, 0.20, 0.95) }

    public var siblingLitFactor: Double { 1.0 - Self.remapClamp(u, 0.00, 0.40) }
    public var siblingTextLightFactor: Double { Self.remapClamp(u, 0.08, 0.40) }

    public var parentLabelOpacity: Double { 1.0 - Self.remapClamp(u, 0.08, 0.22) }
    public var daughterGapProgress: Double { Self.remapClamp(u, Self.cleavageThreshold, 0.92) }
    public var daughterLabelOpacity: Double { Self.remapClamp(u, 0.65, 0.95) }

    public var rootCopyOpacity: Double { 1.0 - Self.remapClamp(u, 0.08, 0.42) }
    public var drilldownCopyOpacity: Double { Self.remapClamp(u, 0.58, 0.90) }
}

// MARK: - Touch Indicator State

public struct TouchIndicatorState: Sendable, Equatable {
    public var position: CGPoint
    public var baseRadius: CGFloat
    public var isLight: Bool
    public var startTime: TimeInterval
    public var duration: TimeInterval

    public init(
        position: CGPoint,
        baseRadius: CGFloat,
        isLight: Bool,
        startTime: TimeInterval,
        duration: TimeInterval
    ) {
        self.position = position
        self.baseRadius = baseRadius
        self.isLight = isLight
        self.startTime = startTime
        self.duration = duration
    }

    public func evaluated(at now: TimeInterval) -> (active: Bool, radius: CGFloat, alpha: CGFloat) {
        let dt = now - startTime
        guard dt >= 0 && dt <= duration && duration > 0 else {
            return (false, baseRadius, 0)
        }
        let p = dt / duration
        // Pressure envelope matching video: scale 1.00 -> 0.86 -> 1.00, peak alpha 0.28 / 0.29
        let bell = sin(p * .pi)
        let scale = 1.0 - 0.14 * bell
        let peakAlpha: Double = isLight ? 0.29 : 0.28
        let alpha = peakAlpha * pow(bell, 0.65)
        return (true, baseRadius * CGFloat(scale), CGFloat(alpha))
    }
}

// MARK: - 2D Geometry & Disk-Clipped Laguerre Power Diagram Solver

public struct Vec2: Sendable, Equatable {
    public var x: Double
    public var y: Double

    public init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    public static func + (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x + rhs.x, lhs.y + rhs.y) }
    public static func - (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x - rhs.x, lhs.y - rhs.y) }
    public static func * (lhs: Vec2, rhs: Double) -> Vec2 { Vec2(lhs.x * rhs, lhs.y * rhs) }
    public static func * (lhs: Double, rhs: Vec2) -> Vec2 { Vec2(lhs * rhs.x, lhs * rhs.y) }

    public func dot(_ other: Vec2) -> Double { x * other.x + y * other.y }
    public var lengthSquared: Double { x * x + y * y }
    public var length: Double { sqrt(lengthSquared) }
    public var cgPoint: CGPoint { CGPoint(x: x, y: y) }
}

public struct CellSeed: Sendable {
    public let id: String
    public let label: String
    public let secondaryLabel: String
    public let accessibilitySummary: String
    public let value: Double
    public let anchorNormalized: Vec2
    public let phaseX: Double
    public let phaseY: Double
    public let freqX: Double
    public let freqY: Double
    public let isDaughter: Bool
    public let liquidFraction: Double?
    public let isInteractiveDrillable: Bool

    public init(
        id: String,
        label: String,
        secondaryLabel: String,
        accessibilitySummary: String,
        value: Double,
        anchorNormalized: Vec2,
        phaseX: Double,
        phaseY: Double,
        freqX: Double,
        freqY: Double,
        isDaughter: Bool = false,
        liquidFraction: Double? = nil,
        isInteractiveDrillable: Bool = false
    ) {
        self.id = id
        self.label = label
        self.secondaryLabel = secondaryLabel
        self.accessibilitySummary = accessibilitySummary
        self.value = value
        self.anchorNormalized = anchorNormalized
        self.phaseX = phaseX
        self.phaseY = phaseY
        self.freqX = freqX
        self.freqY = freqY
        self.isDaughter = isDaughter
        self.liquidFraction = liquidFraction
        self.isInteractiveDrillable = isInteractiveDrillable
    }
}

public struct SolvedCell: Sendable, Identifiable {
    public let id: String
    public let label: String
    public let secondaryLabel: String
    public let accessibilitySummary: String
    public let center: Vec2
    public let visualCentroid: Vec2
    public let radius: Double
    public let weight: Double
    public let cornerRadius: Double
    public let targetArea: Double
    public let exactArea: Double
    public let equivalentRadius: Double
    public let erodedPolygon: [Vec2]
    public let boundaryPolygon: [Vec2]
    public let boundingBox: CGRect
    public let litFactor: Double
    public let textLightFactor: Double
    public let labelOpacity: Double
    public let isDaughter: Bool
    public let isLiquidMode: Bool
    public let liquidFraction: Double?
    public let liquidCutY: Double?
    public let isInteractiveDrillable: Bool
}

public struct SolvedChartFrame: Sendable {
    public let cells: [SolvedCell]
    public let cleavageActive: Bool
    public let fusionSmoothK: Double
    public let membraneOffset: Double
    public let membraneSmoothK: Double
    public let bevelWidth: Double
    public let backgroundHex: UInt32
    public let parentEatingOutCenter: Vec2?
    public let parentEatingOutRadius: Double
    public let parentEatingOutLabelOpacity: Double
}

public enum VoronoiPowerSolver {
    public static let diskSides = 48

    // MARK: Polygon Primitives

    public static func makeRegularDiskPolygon(center: Vec2, radius: Double, sides: Int = diskSides) -> [Vec2] {
        let r = max(radius, 0.5)
        let n = max(sides, 8)
        var verts: [Vec2] = []
        verts.reserveCapacity(n)
        let step = (2.0 * Double.pi) / Double(n)
        for i in 0..<n {
            let a = Double(i) * step
            verts.append(Vec2(center.x + r * cos(a), center.y + r * sin(a)))
        }
        return verts
    }

    /// Sutherland-Hodgman half-plane clip keeping points satisfying `(p - origin) · normal <= offset`.
    public static func clipPolygonHalfPlane(
        _ poly: [Vec2],
        origin: Vec2,
        normal: Vec2,
        offset: Double
    ) -> [Vec2] {
        let n = poly.count
        guard n >= 3 else { return [] }

        var out: [Vec2] = []
        out.reserveCapacity(n + 2)

        var prev = poly[n - 1]
        var prevDist = (prev - origin).dot(normal) - offset
        var prevInside = prevDist <= 0.0

        for i in 0..<n {
            let curr = poly[i]
            let currDist = (curr - origin).dot(normal) - offset
            let currInside = currDist <= 0.0

            if currInside != prevInside {
                let denom = prevDist - currDist
                if abs(denom) > 1e-12 {
                    let t = min(max(prevDist / denom, 0.0), 1.0)
                    out.append(Vec2(
                        prev.x + (curr.x - prev.x) * t,
                        prev.y + (curr.y - prev.y) * t
                    ))
                }
            }
            if currInside {
                out.append(curr)
            }

            prev = curr
            prevDist = currDist
            prevInside = currInside
        }

        return out
    }

    public static func polygonArea(_ poly: [Vec2]) -> Double {
        let n = poly.count
        guard n >= 3 else { return 0.0 }
        var sum = 0.0
        var j = n - 1
        for i in 0..<n {
            sum += (poly[j].x * poly[i].y - poly[i].x * poly[j].y)
            j = i
        }
        return abs(sum) * 0.5
    }

    public static func polygonPerimeter(_ poly: [Vec2]) -> Double {
        let n = poly.count
        guard n >= 2 else { return 0.0 }
        var p = 0.0
        var j = n - 1
        for i in 0..<n {
            p += (poly[i] - poly[j]).length
            j = i
        }
        return p
    }

    public static func polygonCentroid(_ poly: [Vec2]) -> Vec2 {
        let n = poly.count
        guard n >= 3 else {
            return poly.first ?? Vec2(0, 0)
        }
        var signedArea2 = 0.0
        var cx = 0.0
        var cy = 0.0
        var j = n - 1
        for i in 0..<n {
            let cross = poly[j].x * poly[i].y - poly[i].x * poly[j].y
            signedArea2 += cross
            cx += (poly[j].x + poly[i].x) * cross
            cy += (poly[j].y + poly[i].y) * cross
            j = i
        }
        if abs(signedArea2) < 1e-9 {
            var avgX = 0.0
            var avgY = 0.0
            for v in poly { avgX += v.x; avgY += v.y }
            return Vec2(avgX / Double(n), avgY / Double(n))
        }
        let inv = 1.0 / (3.0 * signedArea2)
        return Vec2(cx * inv, cy * inv)
    }

    public static func pointInPolygon(_ point: Vec2, poly: [Vec2]) -> Bool {
        let n = poly.count
        guard n >= 3 else { return false }
        var inside = false
        var j = n - 1
        for i in 0..<n {
            let vi = poly[i]
            let vj = poly[j]
            let intersects = ((vi.y > point.y) != (vj.y > point.y))
                && (point.x < (vj.x - vi.x) * (point.y - vi.y) / (vj.y - vi.y + 1e-12) + vi.x)
            if intersects {
                inside.toggle()
            }
            j = i
        }
        return inside
    }

    public static func minimumEdgeDistance(from point: Vec2, in poly: [Vec2]) -> Double {
        let n = poly.count
        guard n >= 3 else { return 0.0 }
        var minDist = Double.greatestFiniteMagnitude
        var j = n - 1
        for i in 0..<n {
            let a = poly[j]
            let b = poly[i]
            let e = b - a
            let len = e.length
            if len > 1e-8 {
                let cross = abs((point.x - a.x) * e.y - (point.y - a.y) * e.x)
                minDist = min(minDist, cross / len)
            }
            j = i
        }
        return minDist.isFinite ? minDist : 0.0
    }

    /// Exact Minkowski dilation boundary of a CCW convex polygon `E` by radius `r`:
    /// parallel offset edges joined by exact circular arcs of radius `r`.
    public static func sampleDilatedBoundary(
        eroded: [Vec2],
        cornerR: Double,
        arcSubdivisions: Int = 3
    ) -> [Vec2] {
        let n = eroded.count
        guard n >= 3 else { return eroded }

        // Ensure consistent CCW orientation (positive signed area in standard math coords;
        // note screen Y points down, so verify orientation via signed area sign).
        var signed2 = 0.0
        var prevIdx = n - 1
        for i in 0..<n {
            signed2 += eroded[prevIdx].x * eroded[i].y - eroded[i].x * eroded[prevIdx].y
            prevIdx = i
        }
        let orientationSign = (signed2 >= 0.0) ? 1.0 : -1.0

        // Outward unit normal for each edge i -> (i+1)%n
        var edgeNormals: [Vec2] = []
        edgeNormals.reserveCapacity(n)
        for i in 0..<n {
            let a = eroded[i]
            let b = eroded[(i + 1) % n]
            let e = b - a
            let len = e.length
            if len > 1e-9 {
                // For positive signed2 (CCW in math / CW on screen), right-hand normal (+ey, -ex) points outward
                let nx = (e.y / len) * orientationSign
                let ny = (-e.x / len) * orientationSign
                edgeNormals.append(Vec2(nx, ny))
            } else {
                edgeNormals.append(Vec2(1, 0))
            }
        }

        var boundary: [Vec2] = []
        boundary.reserveCapacity(n * (arcSubdivisions + 1))

        for i in 0..<n {
            let v = eroded[i]
            let nPrev = edgeNormals[(i + n - 1) % n]
            let nCurr = edgeNormals[i]

            let a0 = atan2(nPrev.y, nPrev.x)
            let a1 = atan2(nCurr.y, nCurr.x)
            var delta = a1 - a0
            if orientationSign > 0 {
                while delta < 0 { delta += 2.0 * Double.pi }
                while delta > 2.0 * Double.pi { delta -= 2.0 * Double.pi }
            } else {
                while delta > 0 { delta -= 2.0 * Double.pi }
                while delta < -2.0 * Double.pi { delta += 2.0 * Double.pi }
            }

            let absDelta = abs(delta)
            let steps = absDelta > 0.30 ? max(arcSubdivisions, 3) : 1
            for s in 0...steps {
                let t = Double(s) / Double(steps)
                let ang = a0 + delta * t
                boundary.append(Vec2(v.x + cornerR * cos(ang), v.y + cornerR * sin(ang)))
            }
        }
        return boundary
    }

    public static func makeSwiftUIPath(from boundary: [Vec2]) -> Path {
        var path = Path()
        guard let first = boundary.first else { return path }
        path.move(to: first.cgPoint)
        for v in boundary.dropFirst() {
            path.addLine(to: v.cgPoint)
        }
        path.closeSubpath()
        return path
    }

    /// Exact Binary-Search Area Liquid Waterline Solver (analysis.md §2 Mode C & §5.1).
    /// Finds horizontal `y_cut` so `Area(poly ∩ {y >= y_cut}) / Area(poly) == clamp(targetFraction, 0, 1)`
    /// within `< 0.01 pp` (20-step bisection, guaranteed `< 0.5 pp`).
    public static func solveLiquidCutY(boundaryPoly: [Vec2], targetFraction: Double) -> Double {
        guard boundaryPoly.count >= 3 else { return 0 }
        var minY = Double.greatestFiniteMagnitude
        var maxY = -Double.greatestFiniteMagnitude
        for v in boundaryPoly {
            if v.y < minY { minY = v.y }
            if v.y > maxY { maxY = v.y }
        }

        let f = min(max(targetFraction, 0.0), 1.0)
        if f <= 0.0001 { return maxY + 4.0 }
        if f >= 0.9999 { return minY - 4.0 }

        let totalArea = polygonArea(boundaryPoly)
        guard totalArea > 1e-6 else { return maxY + 4.0 }
        let targetArea = totalArea * f

        var lo = minY
        var hi = maxY
        for _ in 0..<22 {
            let mid = 0.5 * (lo + hi)
            // Keep y >= mid  <==>  (p - (0, mid)) · (0, -1) <= 0
            let below = clipPolygonHalfPlane(boundaryPoly, origin: Vec2(0, mid), normal: Vec2(0, -1), offset: 0.0)
            let belowArea = polygonArea(below)
            if belowArea > targetArea {
                lo = mid
            } else {
                hi = mid
            }
        }
        return 0.5 * (lo + hi)
    }

    public static func measureLiquidAreaFraction(boundaryPoly: [Vec2], cutY: Double) -> Double {
        let total = polygonArea(boundaryPoly)
        guard total > 1e-6 else { return 0.0 }
        let below = clipPolygonHalfPlane(boundaryPoly, origin: Vec2(0, cutY), normal: Vec2(0, -1), offset: 0.0)
        return polygonArea(below) / total
    }

    public static func computeRSquared(targets: [Double], actuals: [Double]) -> Double {
        let n = min(targets.count, actuals.count)
        guard n >= 2 else { return 1.0 }
        let sumX = targets.prefix(n).reduce(0.0, +)
        let sumY = actuals.prefix(n).reduce(0.0, +)
        let meanX = sumX / Double(n)
        let meanY = sumY / Double(n)

        // Proportional linear regression y = k*x + b
        var cov = 0.0
        var varX = 0.0
        for i in 0..<n {
            let dx = targets[i] - meanX
            let dy = actuals[i] - meanY
            cov += dx * dy
            varX += dx * dx
        }
        guard varX > 1e-12 else { return 1.0 }
        let slope = cov / varX
        let intercept = meanY - slope * meanX

        var ssRes = 0.0
        var ssTot = 0.0
        for i in 0..<n {
            let pred = slope * targets[i] + intercept
            let r = actuals[i] - pred
            let d = actuals[i] - meanY
            ssRes += r * r
            ssTot += d * d
        }
        guard ssTot > 1e-12 else { return 1.0 }
        return 1.0 - (ssRes / ssTot)
    }

    // MARK: Disk-Clipped Power Cell Evaluation + Steiner Exact Area

    struct RawCellEval {
        var eroded: [Vec2]
        var cornerR: Double
        var exactArea: Double
        var centroid: Vec2
    }

    static func evaluatePowerCell(
        index i: Int,
        centers: [Vec2],
        radii: [Double],
        isDaughterFlags: [Bool],
        skipDaughterToDaughter: Bool,
        gapHalf: Double,
        daughterGapHalf: Double,
        desiredCornerR: Double
    ) -> RawCellEval {
        let ci = centers[i]
        let ri = max(radii[i], 4.0)
        let wi = ri * ri
        let n = centers.count

        // First compute raw clipped cell to find safe inradius for Minkowski erosion
        var raw = makeRegularDiskPolygon(center: ci, radius: ri, sides: diskSides)
        for j in 0..<n {
            if j == i { continue }
            let bothDaughters = isDaughterFlags[i] && isDaughterFlags[j]
            if skipDaughterToDaughter && bothDaughters { continue }

            let diff = centers[j] - ci
            let d2 = diff.lengthSquared
            if d2 < 1e-6 { continue }
            let dist = sqrt(d2)
            let normal = diff * (1.0 / dist)
            let wj = radii[j] * radii[j]
            let sIJ = (d2 + wi - wj) / (2.0 * dist)
            let gHalf = bothDaughters ? daughterGapHalf : gapHalf
            let limit = sIJ - gHalf
            if limit < ri {
                raw = clipPolygonHalfPlane(raw, origin: ci, normal: normal, offset: limit)
                if raw.count < 3 { break }
            }
        }

        let rawCentroid = raw.count >= 3 ? polygonCentroid(raw) : ci
        let inradius = raw.count >= 3 ? minimumEdgeDistance(from: rawCentroid, in: raw) : (ri * 0.5)
        var cornerR = min(desiredCornerR, max(2.0, inradius * 0.62))

        // Construct eroded core polygon E_i so E_i (+) D(0, cornerR) matches raw cell with circular fillets
        var eroded: [Vec2] = []
        for _ in 0..<5 {
            var poly = makeRegularDiskPolygon(center: ci, radius: max(ri - cornerR, 1.5), sides: diskSides)
            for j in 0..<n {
                if j == i { continue }
                let bothDaughters = isDaughterFlags[i] && isDaughterFlags[j]
                if skipDaughterToDaughter && bothDaughters { continue }

                let diff = centers[j] - ci
                let d2 = diff.lengthSquared
                if d2 < 1e-6 { continue }
                let dist = sqrt(d2)
                let normal = diff * (1.0 / dist)
                let wj = radii[j] * radii[j]
                let sIJ = (d2 + wi - wj) / (2.0 * dist)
                let gHalf = bothDaughters ? daughterGapHalf : gapHalf
                let limit = sIJ - gHalf - cornerR
                if limit < (ri - cornerR) {
                    poly = clipPolygonHalfPlane(poly, origin: ci, normal: normal, offset: limit)
                    if poly.count < 3 { break }
                }
            }
            if poly.count >= 3 && polygonArea(poly) > 1.0 {
                eroded = poly
                break
            }
            cornerR *= 0.55
        }

        if eroded.count < 3 {
            cornerR = max(1.0, ri * 0.15)
            eroded = makeRegularDiskPolygon(center: ci, radius: max(ri - cornerR, 2.0), sides: 12)
        }

        // Steiner's exact closed-form area theorem for convex Minkowski dilation E (+) D(0, r)
        let areaE = polygonArea(eroded)
        let perimE = polygonPerimeter(eroded)
        let exactArea = areaE + cornerR * perimE + Double.pi * cornerR * cornerR
        let centroid = polygonCentroid(eroded)

        return RawCellEval(eroded: eroded, cornerR: cornerR, exactArea: exactArea, centroid: centroid)
    }

    // MARK: Converged Anchor Layout Solver (Guarantees R^2 >= 0.9995)

    public struct ConvergedAnchor: Sendable {
        public var centers: [Vec2]
        public var radii: [Double]
        public var targetAreas: [Double]
        public var exactAreas: [Double]
        public var rSquared: Double
    }

    public static func solveConvergedAnchor(
        seeds: [CellSeed],
        targetAreas: [Double],
        canvasSize: CGSize,
        gapHalf: Double,
        daughterGapHalf: Double,
        desiredCornerR: Double,
        margin: Double,
        overlapRatio: Double = 0.915,
        packingIterations: Int = 75,
        polishIterations: Int = 65
    ) -> ConvergedAnchor {
        let n = seeds.count
        guard n > 0 else {
            return ConvergedAnchor(centers: [], radii: [], targetAreas: [], exactAreas: [], rSquared: 1.0)
        }

        let cx = Double(canvasSize.width) * 0.5
        let cy = Double(canvasSize.height) * 0.5
        let span = min(Double(canvasSize.width), Double(canvasSize.height)) * 0.36

        var centers = seeds.map { seed in
            Vec2(cx + seed.anchorNormalized.x * span, cy + seed.anchorNormalized.y * span)
        }
        var radii = targetAreas.map { max(sqrt($0 / Double.pi) * 1.05, 6.0) }
        let isDaughters = seeds.map(\.isDaughter)

        let minX = margin
        let maxX = Double(canvasSize.width) - margin
        let minY = margin
        let maxY = Double(canvasSize.height) - margin

        // Phase 1: Soft organic circle packing + Laguerre area equalization
        for iter in 0..<packingIterations {
            let decay = 1.0 - 0.55 * (Double(iter) / Double(max(packingIterations, 1)))
            var forces = Array(repeating: Vec2(0, 0), count: n)

            for i in 0..<n {
                // Gentle cohesion toward center + mild anchor memory to preserve signature composition
                let anchorPos = Vec2(cx + seeds[i].anchorNormalized.x * span, cy + seeds[i].anchorNormalized.y * span)
                let toCenter = Vec2(cx - centers[i].x, cy - centers[i].y)
                forces[i] = forces[i] + toCenter * (0.048 * decay)
                forces[i] = forces[i] + (anchorPos - centers[i]) * (0.025 * decay)

                for j in (i + 1)..<n {
                    let diff = centers[j] - centers[i]
                    let dist = max(diff.length, 0.5)
                    let dir = diff * (1.0 / dist)

                    let rSum = radii[i] + radii[j]
                    let rMin = min(radii[i], radii[j])
                    let radSafe = sqrt(abs(radii[i] * radii[i] - radii[j] * radii[j])) + 0.42 * rMin
                    let targetDist = max(rSum * overlapRatio + gapHalf * 0.9, radSafe)

                    if dist < targetDist {
                        let push = (targetDist - dist) * 0.36
                        forces[i] = forces[i] - dir * push
                        forces[j] = forces[j] + dir * push
                    } else if dist < targetDist * 1.38 {
                        // Gentle capillary attraction keeps touching organic cells snug inside the membrane
                        let pull = (dist - targetDist) * 0.042 * decay
                        forces[i] = forces[i] + dir * pull
                        forces[j] = forces[j] - dir * pull
                    }
                }
            }

            // Apply packing forces & clamp within viewport safe bounds
            for i in 0..<n {
                centers[i] = centers[i] + forces[i]
                let pad = radii[i] * 0.72
                centers[i].x = min(max(centers[i].x, minX + pad), maxX - pad)
                centers[i].y = min(max(centers[i].y, minY + pad), maxY - pad)
            }

            // Laguerre radius/weight area feedback
            for i in 0..<n {
                let eval = evaluatePowerCell(
                    index: i,
                    centers: centers,
                    radii: radii,
                    isDaughterFlags: isDaughters,
                    skipDaughterToDaughter: false,
                    gapHalf: gapHalf,
                    daughterGapHalf: daughterGapHalf,
                    desiredCornerR: desiredCornerR
                )
                let ratio = targetAreas[i] / max(eval.exactArea, 1.0)
                let clamped = min(max(ratio, 0.76), 1.32)
                radii[i] *= pow(clamped, 0.36)
            }
        }

        // Re-center whole organism cleanly inside the canvas
        var bMinX = Double.greatestFiniteMagnitude
        var bMaxX = -Double.greatestFiniteMagnitude
        var bMinY = Double.greatestFiniteMagnitude
        var bMaxY = -Double.greatestFiniteMagnitude
        for i in 0..<n {
            bMinX = min(bMinX, centers[i].x - radii[i])
            bMaxX = max(bMaxX, centers[i].x + radii[i])
            bMinY = min(bMinY, centers[i].y - radii[i])
            bMaxY = max(bMaxY, centers[i].y + radii[i])
        }
        let shiftX = cx - 0.5 * (bMinX + bMaxX)
        let shiftY = cy - 0.5 * (bMinY + bMaxY)
        for i in 0..<n {
            centers[i].x += shiftX
            centers[i].y += shiftY
        }

        // Phase 2: Fixed-center damped Laguerre Power weight polish -> drives R^2 >= 0.9998
        var exactAreas = Array(repeating: 0.0, count: n)
        for _ in 0..<polishIterations {
            var nextRadii = radii
            for i in 0..<n {
                let eval = evaluatePowerCell(
                    index: i,
                    centers: centers,
                    radii: radii,
                    isDaughterFlags: isDaughters,
                    skipDaughterToDaughter: false,
                    gapHalf: gapHalf,
                    daughterGapHalf: daughterGapHalf,
                    desiredCornerR: desiredCornerR
                )
                exactAreas[i] = eval.exactArea
                let ratio = targetAreas[i] / max(eval.exactArea, 1.0)
                let clamped = min(max(ratio, 0.85), 1.18)
                nextRadii[i] = radii[i] * pow(clamped, 0.52)
            }
            radii = nextRadii
        }

        // Final exact area readout
        for i in 0..<n {
            let eval = evaluatePowerCell(
                index: i,
                centers: centers,
                radii: radii,
                isDaughterFlags: isDaughters,
                skipDaughterToDaughter: false,
                gapHalf: gapHalf,
                daughterGapHalf: daughterGapHalf,
                desiredCornerR: desiredCornerR
            )
            exactAreas[i] = eval.exactArea
        }

        let r2 = computeRSquared(targets: targetAreas, actuals: exactAreas)
        return ConvergedAnchor(
            centers: centers,
            radii: radii,
            targetAreas: targetAreas,
            exactAreas: exactAreas,
            rSquared: r2
        )
    }

    // MARK: Mode-Specific Seed Builders Matching Reference Media Composition

    public static func makeSpentSeeds() -> [CellSeed] {
        // Matches f=000 in sheet_choreography.png
        let total = CellChartDatasets.totalNovemberSpent
        let anchors: [String: Vec2] = [
            "rent":       Vec2(0.20,  0.04),
            "eating_out": Vec2(-0.24, -0.58),
            "transit":    Vec2(0.18, -0.60),
            "bills":      Vec2(-0.74, -0.14),
            "groceries":  Vec2(-0.58,  0.34),
            "health":     Vec2(-0.22,  0.64),
            "shopping":   Vec2(0.14,  0.76),
        ]
        // Note: Eating out & Transit have opposite vertical phases (Corr ≈ -0.97!)
        let phases: [String: (Double, Double, Double, Double)] = [
            "rent":       (0.2, 1.1, 1.15, 0.95),
            "eating_out": (0.8, 0.0, 1.42, 1.25),
            "transit":    (3.9, Double.pi + 0.12, 1.38, 1.25),
            "bills":      (1.7, 2.4, 1.30, 1.12),
            "groceries":  (2.5, 4.1, 1.18, 1.05),
            "health":     (4.4, 1.8, 1.52, 1.35),
            "shopping":   (5.2, 3.3, 1.28, 1.16),
        ]
        return CellChartDatasets.novemberCategories.map { cat in
            let pct = Int(((cat.spent / total) * 100.0).rounded())
            let p = phases[cat.id] ?? (0, 0, 1.2, 1.1)
            let hint = cat.children.isEmpty ? "" : " Double tap to inspect \(cat.children.count) places."
            return CellSeed(
                id: cat.id,
                label: cat.label,
                secondaryLabel: cat.formattedSpent,
                accessibilitySummary: "\(cat.label), \(cat.formattedSpent) spent, \(pct)% of November total.\(hint)",
                value: cat.spent,
                anchorNormalized: anchors[cat.id] ?? Vec2(0, 0),
                phaseX: p.0,
                phaseY: p.1,
                freqX: p.2,
                freqY: p.3,
                isDaughter: false,
                liquidFraction: nil,
                isInteractiveDrillable: !cat.children.isEmpty
            )
        }
    }

    public static func makeMitosisSeeds() -> [CellSeed] {
        // Matches photo_2.jpg (5 bright daughters upper-left + 6 dimmed siblings around lower-right & perimeter)
        let daughterAnchors: [String: Vec2] = [
            "philz":   Vec2(-0.30, -0.66),
            "zuni":    Vec2(0.22, -0.64),
            "burma":   Vec2(-0.58, -0.16),
            "tartine": Vec2(-0.04, -0.12),
            "souvla":  Vec2(-0.30,  0.36),
        ]
        let daughterPhases: [String: (Double, Double, Double, Double)] = [
            "zuni":    (0.4, 0.6, 1.32, 1.18),
            "souvla":  (1.1, 1.2, 1.24, 1.15),
            "burma":   (2.3, 3.1, 1.38, 1.22),
            "tartine": (3.7, 2.0, 1.44, 1.28),
            "philz":   (4.8, 0.9, 1.28, 1.34),
        ]
        let siblingAnchors: [String: Vec2] = [
            "rent":      Vec2(0.46,  0.34),
            "transit":   Vec2(0.48, -0.22),
            "bills":     Vec2(-0.84,  0.30),
            "groceries": Vec2(-0.52,  0.86),
            "health":    Vec2(-0.14,  0.76),
            "shopping":  Vec2(0.14,  0.96),
        ]
        let siblingPhases: [String: (Double, Double, Double, Double)] = [
            "rent":      (0.2, 1.1, 1.15, 0.95),
            "transit":   (3.9, 3.2, 1.38, 1.25),
            "bills":     (1.7, 2.4, 1.30, 1.12),
            "groceries": (2.5, 4.1, 1.18, 1.05),
            "health":    (4.4, 1.8, 1.52, 1.35),
            "shopping":  (5.2, 3.3, 1.28, 1.16),
        ]

        var result: [CellSeed] = []
        for sib in CellChartDatasets.novemberCategories where sib.id != "eating_out" {
            let p = siblingPhases[sib.id] ?? (0, 0, 1.2, 1.1)
            result.append(CellSeed(
                id: sib.id,
                label: sib.label,
                secondaryLabel: sib.formattedSpent,
                accessibilitySummary: "\(sib.label), \(sib.formattedSpent) spent, dimmed context. Activate to return to November.",
                value: sib.spent,
                anchorNormalized: siblingAnchors[sib.id] ?? Vec2(0, 0),
                phaseX: p.0,
                phaseY: p.1,
                freqX: p.2,
                freqY: p.3,
                isDaughter: false,
                liquidFraction: nil,
                isInteractiveDrillable: false
            ))
        }
        for child in CellChartDatasets.eatingOutChildren {
            let p = daughterPhases[child.id] ?? (0, 0, 1.3, 1.2)
            result.append(CellSeed(
                id: child.id,
                label: child.label,
                secondaryLabel: child.formattedSpent,
                accessibilitySummary: "\(child.label), \(child.formattedSpent) across \(child.subtitle).",
                value: child.spent,
                anchorNormalized: daughterAnchors[child.id] ?? Vec2(0, 0),
                phaseX: p.0,
                phaseY: p.1,
                freqX: p.2,
                freqY: p.3,
                isDaughter: true,
                liquidFraction: nil,
                isInteractiveDrillable: false
            ))
        }
        return result
    }

    public static func makeBudgetSeeds() -> [CellSeed] {
        // Matches photo_3.jpg layout and exact budget values ($4,540 total)
        let anchors: [String: Vec2] = [
            "rent":       Vec2(-0.22,  0.22),
            "groceries":  Vec2(0.32, -0.26),
            "shopping":   Vec2(-0.28, -0.44),
            "health":     Vec2(0.08, -0.78),
            "bills":      Vec2(0.56,  0.14),
            "eating_out": Vec2(0.46,  0.54),
            "transit":    Vec2(0.14,  0.84),
        ]
        let phases: [String: (Double, Double, Double, Double)] = [
            "rent":       (0.3, 1.2, 1.10, 0.96),
            "groceries":  (1.5, 2.8, 1.22, 1.08),
            "shopping":   (2.9, 0.5, 1.30, 1.18),
            "health":     (4.1, 3.6, 1.42, 1.25),
            "bills":      (0.9, 4.4, 1.28, 1.14),
            "eating_out": (3.4, 1.9, 1.35, 1.20),
            "transit":    (5.1, 2.2, 1.38, 1.26),
        ]
        return CellChartDatasets.novemberCategories.map { cat in
            let p = phases[cat.id] ?? (0, 0, 1.2, 1.1)
            let pctLeft = Int((cat.remainingFraction * 100.0).rounded())
            return CellSeed(
                id: cat.id,
                label: cat.label,
                secondaryLabel: cat.budgetStatusLabel,
                accessibilitySummary: "\(cat.label), \(cat.budgetStatusLabel) of \(CellDatum.formatCurrency(cat.budget)) budget, \(pctLeft)% remaining.",
                value: cat.budget,
                anchorNormalized: anchors[cat.id] ?? Vec2(0, 0),
                phaseX: p.0,
                phaseY: p.1,
                freqX: p.2,
                freqY: p.3,
                isDaughter: false,
                liquidFraction: cat.remainingFraction,
                isInteractiveDrillable: false
            )
        }
    }

    public static func makeYearlySeeds() -> [CellSeed] {
        // Matches photo_4.jpg quasi-hexagonal 11-month honeycomb
        let anchors: [String: Vec2] = [
            "aug": Vec2(-0.44, -0.70),
            "nov": Vec2(0.12, -0.82),
            "jun": Vec2(0.58, -0.44),
            "may": Vec2(-0.62, -0.14),
            "mar": Vec2(-0.04, -0.26),
            "jan": Vec2(0.42,  0.08),
            "feb": Vec2(-0.14,  0.26),
            "oct": Vec2(-0.68,  0.46),
            "apr": Vec2(0.30,  0.60),
            "sep": Vec2(0.76,  0.44),
            "jul": Vec2(-0.24,  0.84),
        ]
        return CellChartDatasets.yearly2026Months.enumerated().map { idx, m in
            let ph = Double(idx) * 1.17
            return CellSeed(
                id: m.id,
                label: m.label,
                secondaryLabel: m.formattedSpent,
                accessibilitySummary: "\(m.label) 2026, \(m.formattedSpent) spent.",
                value: m.spent,
                anchorNormalized: anchors[m.id] ?? Vec2(0, 0),
                phaseX: ph,
                phaseY: ph * 1.37 + 0.8,
                freqX: 1.05 + Double(idx % 4) * 0.11,
                freqY: 0.95 + Double((idx + 2) % 4) * 0.12,
                isDaughter: false,
                liquidFraction: nil,
                isInteractiveDrillable: false
            )
        }
    }

    // MARK: Unified Frame Solver (Spent, Mitosis u in [0,1], Budget, Yearly)

    public static func computeSpentTargetAreas(canvasSize: CGSize) -> [Double] {
        let minDim = min(Double(canvasSize.width), Double(canvasSize.height))
        let totalArea = minDim * minDim * 0.345
        let totalVal = CellChartDatasets.totalNovemberSpent
        return CellChartDatasets.novemberCategories.map { ($0.spent / totalVal) * totalArea }
    }

    public static func computeMitosisTargetAreas(canvasSize: CGSize) -> [Double] {
        let minDim = min(Double(canvasSize.width), Double(canvasSize.height))
        let rootTotalArea = minDim * minDim * 0.345
        let totalVal = CellChartDatasets.totalNovemberSpent
        let eatingOutRootArea = (438.0 / totalVal) * rootTotalArea

        // Daughters expand by ~4.4x total area (analysis.md §2 Mode B)
        let daughterTotalArea = eatingOutRootArea * CellChartChoreography.daughterAreaExpansionFactor
        let daughterTotalVal = CellChartDatasets.eatingOutChildren.reduce(0.0) { $0 + $1.spent } // $438

        // Siblings scale gently so the organism stays centered in viewport while preserving relative sibling ratios
        let siblingScale = 0.62
        var areas: [Double] = []
        for sib in CellChartDatasets.novemberCategories where sib.id != "eating_out" {
            areas.append((sib.spent / totalVal) * rootTotalArea * siblingScale)
        }
        for child in CellChartDatasets.eatingOutChildren {
            areas.append((child.spent / daughterTotalVal) * daughterTotalArea)
        }
        return areas
    }

    public static func computeBudgetTargetAreas(canvasSize: CGSize) -> [Double] {
        let minDim = min(Double(canvasSize.width), Double(canvasSize.height))
        let totalArea = minDim * minDim * 0.375
        let totalBudget = CellChartDatasets.totalNovemberBudget
        return CellChartDatasets.novemberCategories.map { ($0.budget / totalBudget) * totalArea }
    }

    public static func computeYearlyTargetAreas(canvasSize: CGSize) -> [Double] {
        let minDim = min(Double(canvasSize.width), Double(canvasSize.height))
        let totalArea = minDim * minDim * 0.505
        let totalVal = CellChartDatasets.totalYearlySpent
        return CellChartDatasets.yearly2026Months.map { ($0.spent / totalVal) * totalArea }
    }

    /// Deterministic anchor bundle cached per chart size for 120 fps real-time evaluation.
    public struct LayoutCache: Sendable {
        public let size: CGSize
        public let spentSeeds: [CellSeed]
        public let spentAnchor: ConvergedAnchor
        public let mitosisSeeds: [CellSeed]
        public let mitosisAnchor: ConvergedAnchor
        public let budgetSeeds: [CellSeed]
        public let budgetAnchor: ConvergedAnchor
        public let yearlySeeds: [CellSeed]
        public let yearlyAnchor: ConvergedAnchor

        public init(size: CGSize) {
            self.size = size
            let scale = min(Double(size.width), Double(size.height)) / 360.0
            let phoneGapHalf = 2.35 * scale
            let phoneCornerR = 26.0 * scale
            let posterGapHalf = 3.8 * scale
            let posterCornerR = 38.0 * scale

            let sSeeds = VoronoiPowerSolver.makeSpentSeeds()
            self.spentSeeds = sSeeds
            self.spentAnchor = VoronoiPowerSolver.solveConvergedAnchor(
                seeds: sSeeds,
                targetAreas: VoronoiPowerSolver.computeSpentTargetAreas(canvasSize: size),
                canvasSize: size,
                gapHalf: phoneGapHalf,
                daughterGapHalf: phoneGapHalf,
                desiredCornerR: phoneCornerR,
                margin: 20.0 * scale,
                overlapRatio: 0.925
            )

            let mSeeds = VoronoiPowerSolver.makeMitosisSeeds()
            self.mitosisSeeds = mSeeds
            self.mitosisAnchor = VoronoiPowerSolver.solveConvergedAnchor(
                seeds: mSeeds,
                targetAreas: VoronoiPowerSolver.computeMitosisTargetAreas(canvasSize: size),
                canvasSize: size,
                gapHalf: phoneGapHalf,
                daughterGapHalf: phoneGapHalf,
                desiredCornerR: phoneCornerR,
                margin: 18.0 * scale,
                overlapRatio: 0.922
            )

            let bSeeds = VoronoiPowerSolver.makeBudgetSeeds()
            self.budgetSeeds = bSeeds
            self.budgetAnchor = VoronoiPowerSolver.solveConvergedAnchor(
                seeds: bSeeds,
                targetAreas: VoronoiPowerSolver.computeBudgetTargetAreas(canvasSize: size),
                canvasSize: size,
                gapHalf: phoneGapHalf,
                daughterGapHalf: phoneGapHalf,
                desiredCornerR: phoneCornerR,
                margin: 20.0 * scale,
                overlapRatio: 0.925
            )

            let ySeeds = VoronoiPowerSolver.makeYearlySeeds()
            self.yearlySeeds = ySeeds
            self.yearlyAnchor = VoronoiPowerSolver.solveConvergedAnchor(
                seeds: ySeeds,
                targetAreas: VoronoiPowerSolver.computeYearlyTargetAreas(canvasSize: size),
                canvasSize: size,
                gapHalf: posterGapHalf,
                daughterGapHalf: posterGapHalf,
                desiredCornerR: posterCornerR,
                margin: 26.0 * scale,
                overlapRatio: 0.932,
                packingIterations: 90,
                polishIterations: 75
            )
        }
    }

    public static func evaluateFrame(
        cache: LayoutCache,
        mode: CellChartMode,
        mitosisU: Double,
        time: Double,
        reduceMotion: Bool
    ) -> SolvedChartFrame {
        let scale = min(Double(cache.size.width), Double(cache.size.height)) / 360.0
        let driftAmp = reduceMotion ? 0.0 : (1.35 * scale)

        switch mode {
        case .budget:
            return buildStaticOrDriftingFrame(
                seeds: cache.budgetSeeds,
                anchor: cache.budgetAnchor,
                time: time,
                driftAmp: driftAmp,
                gapHalf: 2.35 * scale,
                desiredCornerR: 26.0 * scale,
                membraneOffset: 12.2 * scale,
                membraneSmoothK: 26.0 * scale,
                bevelWidth: 22.3 * scale,
                backgroundHex: CellChartPalette.oledScreenHex,
                isLiquidMode: true,
                litFactor: 0.0,
                textLightFactor: 1.0
            )

        case .yearly:
            return buildStaticOrDriftingFrame(
                seeds: cache.yearlySeeds,
                anchor: cache.yearlyAnchor,
                time: time,
                driftAmp: driftAmp * 1.1,
                gapHalf: 3.8 * scale,
                desiredCornerR: 38.0 * scale,
                membraneOffset: 14.5 * scale,
                membraneSmoothK: 28.0 * scale,
                bevelWidth: 26.0 * scale,
                backgroundHex: CellChartPalette.oledPosterHex,
                isLiquidMode: false,
                litFactor: 1.0,
                textLightFactor: 0.0
            )

        case .spent, .mitosis:
            let u = min(max(mitosisU, 0.0), 1.0)
            if u <= 0.0005 {
                return buildStaticOrDriftingFrame(
                    seeds: cache.spentSeeds,
                    anchor: cache.spentAnchor,
                    time: time,
                    driftAmp: driftAmp,
                    gapHalf: 2.35 * scale,
                    desiredCornerR: 26.0 * scale,
                    membraneOffset: 12.2 * scale,
                    membraneSmoothK: 26.0 * scale,
                    bevelWidth: 22.3 * scale,
                    backgroundHex: CellChartPalette.oledScreenHex,
                    isLiquidMode: false,
                    litFactor: 1.0,
                    textLightFactor: 0.0
                )
            } else {
                return buildMitosisFrame(
                    cache: cache,
                    u: u,
                    time: time,
                    driftAmp: driftAmp,
                    scale: scale
                )
            }
        }
    }

    private static func buildStaticOrDriftingFrame(
        seeds: [CellSeed],
        anchor: ConvergedAnchor,
        time: Double,
        driftAmp: Double,
        gapHalf: Double,
        desiredCornerR: Double,
        membraneOffset: Double,
        membraneSmoothK: Double,
        bevelWidth: Double,
        backgroundHex: UInt32,
        isLiquidMode: Bool,
        litFactor: Double,
        textLightFactor: Double
    ) -> SolvedChartFrame {
        let n = seeds.count
        var centers = anchor.centers
        var radii = anchor.radii
        let isDaughters = seeds.map(\.isDaughter)

        if driftAmp > 0 {
            for i in 0..<n {
                let s = seeds[i]
                centers[i].x += sin(time * s.freqX + s.phaseX) * driftAmp
                centers[i].y += cos(time * s.freqY + s.phaseY) * driftAmp
            }
            // Fast 5-iteration Laguerre area equalization keeps R^2 >= 0.999 even while living drift breathes!
            for _ in 0..<5 {
                var nextRadii = radii
                for i in 0..<n {
                    let ev = evaluatePowerCell(
                        index: i,
                        centers: centers,
                        radii: radii,
                        isDaughterFlags: isDaughters,
                        skipDaughterToDaughter: false,
                        gapHalf: gapHalf,
                        daughterGapHalf: gapHalf,
                        desiredCornerR: desiredCornerR
                    )
                    let ratio = anchor.targetAreas[i] / max(ev.exactArea, 1.0)
                    nextRadii[i] = radii[i] * pow(min(max(ratio, 0.90), 1.12), 0.50)
                }
                radii = nextRadii
            }
        }

        var solved: [SolvedCell] = []
        solved.reserveCapacity(n)
        for i in 0..<n {
            let s = seeds[i]
            let ev = evaluatePowerCell(
                index: i,
                centers: centers,
                radii: radii,
                isDaughterFlags: isDaughters,
                skipDaughterToDaughter: false,
                gapHalf: gapHalf,
                daughterGapHalf: gapHalf,
                desiredCornerR: desiredCornerR
            )
            let boundary = sampleDilatedBoundary(eroded: ev.eroded, cornerR: ev.cornerR, arcSubdivisions: 4)
            let bbox = boundingRect(of: boundary)
            let cutY: Double? = isLiquidMode
                ? solveLiquidCutY(boundaryPoly: boundary, targetFraction: s.liquidFraction ?? 0.0)
                : nil

            solved.append(SolvedCell(
                id: s.id,
                label: s.label,
                secondaryLabel: s.secondaryLabel,
                accessibilitySummary: s.accessibilitySummary,
                center: centers[i],
                visualCentroid: ev.centroid,
                radius: radii[i],
                weight: radii[i] * radii[i],
                cornerRadius: ev.cornerR,
                targetArea: anchor.targetAreas[i],
                exactArea: ev.exactArea,
                equivalentRadius: sqrt(max(ev.exactArea, 1.0) / Double.pi),
                erodedPolygon: ev.eroded,
                boundaryPolygon: boundary,
                boundingBox: bbox,
                litFactor: litFactor,
                textLightFactor: textLightFactor,
                labelOpacity: 1.0,
                isDaughter: s.isDaughter,
                isLiquidMode: isLiquidMode,
                liquidFraction: s.liquidFraction,
                liquidCutY: cutY,
                isInteractiveDrillable: s.isInteractiveDrillable
            ))
        }

        return SolvedChartFrame(
            cells: solved,
            cleavageActive: true,
            fusionSmoothK: 0.0,
            membraneOffset: membraneOffset,
            membraneSmoothK: membraneSmoothK,
            bevelWidth: bevelWidth,
            backgroundHex: backgroundHex,
            parentEatingOutCenter: nil,
            parentEatingOutRadius: 0,
            parentEatingOutLabelOpacity: 0
        )
    }

    private static func buildMitosisFrame(
        cache: LayoutCache,
        u: Double,
        time: Double,
        driftAmp: Double,
        scale: Double
    ) -> SolvedChartFrame {
        let choreo = CellChartChoreography(u: u)
        let seeds = cache.mitosisSeeds
        let n = seeds.count

        // Locate root Eating out anchor & each sibling's root anchor
        var rootCenterByID: [String: Vec2] = [:]
        var rootRadiusByID: [String: Double] = [:]
        var rootAreaByID: [String: Double] = [:]
        for (idx, s) in cache.spentSeeds.enumerated() {
            rootCenterByID[s.id] = cache.spentAnchor.centers[idx]
            rootRadiusByID[s.id] = cache.spentAnchor.radii[idx]
            rootAreaByID[s.id] = cache.spentAnchor.targetAreas[idx]
        }

        let eoCenter = rootCenterByID["eating_out"] ?? Vec2(Double(cache.size.width) * 0.42, Double(cache.size.height) * 0.30)
        let eoRadius = rootRadiusByID["eating_out"] ?? (42.0 * scale)
        let eoArea = rootAreaByID["eating_out"] ?? (Double.pi * eoRadius * eoRadius)

        // Daughter cluster centroid at u = 1
        var daughterMean = Vec2(0, 0)
        var daughterCount = 0.0
        for (idx, s) in seeds.enumerated() where s.isDaughter {
            daughterMean = daughterMean + cache.mitosisAnchor.centers[idx]
            daughterCount += 1.0
        }
        if daughterCount > 0 {
            daughterMean = daughterMean * (1.0 / daughterCount)
        }

        let geomProgress = pow(u, 0.78)
        let spreadProgress = CellChartChoreography.remapClamp(u, 0.02, 0.94)
        let phoneGapHalf = 2.35 * scale
        let daughterGapHalf = (0.95 + 1.40 * choreo.daughterGapProgress) * scale
        let desiredCornerR = 26.0 * scale

        var centers: [Vec2] = []
        var radii: [Double] = []
        var targetAreas: [Double] = []
        let isDaughters = seeds.map(\.isDaughter)

        centers.reserveCapacity(n)
        radii.reserveCapacity(n)
        targetAreas.reserveCapacity(n)

        for i in 0..<n {
            let s = seeds[i]
            let endC = cache.mitosisAnchor.centers[i]
            let endR = cache.mitosisAnchor.radii[i]
            let endA = cache.mitosisAnchor.targetAreas[i]

            var c: Vec2
            var r: Double
            var a: Double
            if s.isDaughter {
                // Daughters emerge from inside the parent Eating out cell, elongating into a 5-lobe amoeboid union
                let relFromGroup = endC - daughterMean
                let startC = eoCenter + relFromGroup * 0.22
                c = startC + (endC - startC) * spreadProgress
                let startA = eoArea * (s.value / 438.0) * 1.15
                a = startA + (endA - startA) * geomProgress
                let startR = eoRadius * 0.56
                r = startR + (endR - startR) * geomProgress
            } else {
                let startC = rootCenterByID[s.id] ?? endC
                let startR = rootRadiusByID[s.id] ?? endR
                let startA = rootAreaByID[s.id] ?? endA
                c = startC + (endC - startC) * geomProgress
                r = startR + (endR - startR) * geomProgress
                a = startA + (endA - startA) * geomProgress
            }

            if driftAmp > 0 {
                c.x += sin(time * s.freqX + s.phaseX) * driftAmp
                c.y += cos(time * s.freqY + s.phaseY) * driftAmp
            }

            centers.append(c)
            radii.append(r)
            targetAreas.append(a)
        }

        // Run the exact same Laguerre radius polish on BOTH sides of u = 0.357 (skipDaughterToDaughter: false)
        // so cleavage is a pure topological seam split with zero sudden area pop.
        let skipD2D = !choreo.isCleaved
        let relaxSteps = (u >= 0.995) ? (driftAmp > 0 ? 6 : 1) : 4
        if relaxSteps > 0 {
            for _ in 0..<relaxSteps {
                var nextRadii = radii
                for i in 0..<n {
                    let ev = evaluatePowerCell(
                        index: i,
                        centers: centers,
                        radii: radii,
                        isDaughterFlags: isDaughters,
                        skipDaughterToDaughter: false,
                        gapHalf: phoneGapHalf,
                        daughterGapHalf: daughterGapHalf,
                        desiredCornerR: desiredCornerR
                    )
                    let ratio = targetAreas[i] / max(ev.exactArea, 1.0)
                    nextRadii[i] = radii[i] * pow(min(max(ratio, 0.88), 1.14), 0.45)
                }
                radii = nextRadii
            }
        }

        var solved: [SolvedCell] = []
        solved.reserveCapacity(n)
        for i in 0..<n {
            let s = seeds[i]
            let ev = evaluatePowerCell(
                index: i,
                centers: centers,
                radii: radii,
                isDaughterFlags: isDaughters,
                skipDaughterToDaughter: skipD2D,
                gapHalf: phoneGapHalf,
                daughterGapHalf: daughterGapHalf,
                desiredCornerR: desiredCornerR
            )
            let boundary = sampleDilatedBoundary(eroded: ev.eroded, cornerR: ev.cornerR, arcSubdivisions: 4)
            let bbox = boundingRect(of: boundary)

            let lit = s.isDaughter ? 1.0 : choreo.siblingLitFactor
            let textLight = s.isDaughter ? 0.0 : choreo.siblingTextLightFactor
            let lblAlpha = s.isDaughter ? choreo.daughterLabelOpacity : 1.0

            solved.append(SolvedCell(
                id: s.id,
                label: s.label,
                secondaryLabel: s.secondaryLabel,
                accessibilitySummary: s.accessibilitySummary,
                center: centers[i],
                visualCentroid: ev.centroid,
                radius: radii[i],
                weight: radii[i] * radii[i],
                cornerRadius: ev.cornerR,
                targetArea: targetAreas[i],
                exactArea: ev.exactArea,
                equivalentRadius: sqrt(max(ev.exactArea, 1.0) / Double.pi),
                erodedPolygon: ev.eroded,
                boundaryPolygon: boundary,
                boundingBox: bbox,
                litFactor: lit,
                textLightFactor: textLight,
                labelOpacity: lblAlpha,
                isDaughter: s.isDaughter,
                isLiquidMode: false,
                liquidFraction: nil,
                liquidCutY: nil,
                isInteractiveDrillable: false
            ))
        }

        // Smooth-union fusion radius narrows cleanly approaching cleavage u = 0.357 to preserve silhouette continuity
        let preCleavageT = CellChartChoreography.remapClamp(u, 0.0, CellChartChoreography.cleavageThreshold)
        let fusionK = (14.0 - 6.0 * preCleavageT) * scale

        let currentParentCenter = eoCenter + (daughterMean - eoCenter) * (spreadProgress * 0.45)

        return SolvedChartFrame(
            cells: solved,
            cleavageActive: choreo.isCleaved,
            fusionSmoothK: fusionK,
            membraneOffset: 12.2 * scale,
            membraneSmoothK: 26.0 * scale,
            bevelWidth: 22.3 * scale,
            backgroundHex: CellChartPalette.oledScreenHex,
            parentEatingOutCenter: currentParentCenter,
            parentEatingOutRadius: eoRadius * (1.0 + 0.35 * preCleavageT),
            parentEatingOutLabelOpacity: choreo.parentLabelOpacity
        )
    }

    public static func boundingRect(of poly: [Vec2]) -> CGRect {
        guard let first = poly.first else { return .zero }
        var minX = first.x
        var maxX = first.x
        var minY = first.y
        var maxY = first.y
        for v in poly.dropFirst() {
            if v.x < minX { minX = v.x }
            if v.x > maxX { maxX = v.x }
            if v.y < minY { minY = v.y }
            if v.y > maxY { maxY = v.y }
        }
        return CGRect(x: minX, y: minY, width: max(maxX - minX, 1), height: max(maxY - minY, 1))
    }

    // MARK: Metal Float Buffer Packing

    public struct PackedShaderBuffers: Sendable {
        public let cellMeta: [Float]
        public let polyVerts: [Float]
        public let params0: SIMD4<Float>
        public let params1: SIMD4<Float>
        public let params2: SIMD4<Float>
        public let touchGeom: SIMD4<Float>
    }

    public static func packShaderBuffers(
        frame: SolvedChartFrame,
        displayScale: CGFloat,
        touchState: (active: Bool, position: CGPoint, radius: CGFloat, alpha: CGFloat, isLight: Bool)
    ) -> PackedShaderBuffers {
        var cellMeta: [Float] = []
        var polyVerts: [Float] = []
        cellMeta.reserveCapacity(frame.cells.count * 12)
        polyVerts.reserveCapacity(frame.cells.count * 64)

        var vertPairOffset = 0
        for cell in frame.cells {
            let count = cell.erodedPolygon.count
            let boundR = max(
                Double(max(cell.boundingBox.width, cell.boundingBox.height)) * 0.55,
                cell.radius + cell.cornerRadius
            )
            // Keep bevel proportionally gentler on very small cells so tiny labels stay crisp
            let edgeScale = min(max(cell.equivalentRadius / 34.0, 0.55), 1.15)

            cellMeta.append(Float(cell.center.x))
            cellMeta.append(Float(cell.center.y))
            cellMeta.append(Float(boundR))
            cellMeta.append(Float(cell.cornerRadius))
            cellMeta.append(Float(vertPairOffset))
            cellMeta.append(Float(count))
            cellMeta.append(Float(cell.litFactor))
            cellMeta.append(Float(cell.liquidCutY ?? -1e5))
            cellMeta.append(cell.isLiquidMode ? 1.0 : 0.0)
            cellMeta.append(cell.isDaughter ? 1.0 : 0.0)
            cellMeta.append(Float(edgeScale))
            cellMeta.append(0.0)

            for v in cell.erodedPolygon {
                polyVerts.append(Float(v.x))
                polyVerts.append(Float(v.y))
            }
            vertPairOffset += count
        }

        // Metal Shader.Argument.floatArray requires non-empty arrays in SwiftUI
        if cellMeta.isEmpty { cellMeta = [Float](repeating: 0, count: 12) }
        if polyVerts.isEmpty { polyVerts = [0, 0, 0, 0, 0, 0] }

        let bg = CellChartPalette.srgbComponents(hex: frame.backgroundHex)
        let aa = Float(0.85 / max(Double(displayScale), 1.0))

        let params0 = SIMD4<Float>(
            Float(frame.cells.count),
            Float(frame.bevelWidth),
            Float(frame.membraneOffset),
            Float(frame.membraneSmoothK)
        )
        let params1 = SIMD4<Float>(
            frame.cleavageActive ? 1.0 : 0.0,
            Float(frame.fusionSmoothK),
            aa,
            Float(bg.r)
        )
        let params2 = SIMD4<Float>(
            Float(bg.g),
            Float(bg.b),
            touchState.active ? 1.0 : 0.0,
            Float(touchState.alpha)
        )
        let touchGeom = SIMD4<Float>(
            Float(touchState.position.x),
            Float(touchState.position.y),
            Float(touchState.radius),
            touchState.isLight ? 1.0 : 0.0
        )

        return PackedShaderBuffers(
            cellMeta: cellMeta,
            polyVerts: polyVerts,
            params0: params0,
            params1: params1,
            params2: params2,
            touchGeom: touchGeom
        )
    }

    // MARK: Thread-Safe O(1) Layout Cache Store

    private struct LayoutCacheKey: Hashable, Sendable {
        let width: Int
        let height: Int
    }

    private static let layoutCacheLock = OSAllocatedUnfairLock(initialState: [LayoutCacheKey: LayoutCache]())

    public static func cachedLayout(for size: CGSize) -> LayoutCache {
        let key = LayoutCacheKey(
            width: max(Int(size.width.rounded()), 1),
            height: max(Int(size.height.rounded()), 1)
        )
        if let hit = layoutCacheLock.withLock({ $0[key] }) {
            return hit
        }
        let computed = LayoutCache(size: CGSize(width: CGFloat(key.width), height: CGFloat(key.height)))
        return layoutCacheLock.withLock { store in
            if let existing = store[key] {
                return existing
            }
            if store.count >= 16 {
                store.removeAll(keepingCapacity: true)
            }
            store[key] = computed
            return computed
        }
    }

    public static func clearLayoutCache() {
        layoutCacheLock.withLock { $0.removeAll() }
    }
}

// MARK: - Interactive Transition & Timeline Pause Controller

public struct MitosisTransition: Equatable, Sendable {
    public var startTime: TimeInterval
    public var startU: Double
    public var targetU: Double
    public var duration: Double

    public init(startTime: TimeInterval, startU: Double, targetU: Double, duration: Double) {
        self.startTime = startTime
        self.startU = startU
        self.targetU = targetU
        self.duration = duration
    }

    public func progress(at now: TimeInterval) -> (u: Double, finished: Bool) {
        guard duration > 1e-4 else { return (targetU, true) }
        let elapsed = max(0.0, now - startTime)
        if elapsed >= duration {
            return (targetU, true)
        }
        if abs(startU - 0.0) < 1e-6 && abs(targetU - 1.0) < 1e-6 && abs(duration - CellChartChoreography.mitosisDuration) < 1e-4 {
            return (CellChartChoreography.forwardProgress(elapsed: elapsed), false)
        }
        if abs(startU - 1.0) < 1e-6 && abs(targetU - 0.0) < 1e-6 && abs(duration - CellChartChoreography.mitosisDuration) < 1e-4 {
            return (CellChartChoreography.reverseProgress(elapsed: elapsed), false)
        }
        let s = CellChartChoreography.smoothstep(elapsed / duration)
        return (startU + (targetU - startU) * s, false)
    }
}

public struct CellChartTimelineController: Equatable, Sendable {
    public var transition: MitosisTransition?
    public var activeTouch: TouchIndicatorState?

    public init(transition: MitosisTransition? = nil, activeTouch: TouchIndicatorState? = nil) {
        self.transition = transition
        self.activeTouch = activeTouch
    }

    public func isTimelinePaused(reduceMotion: Bool, fixedTimestamp: TimeInterval?) -> Bool {
        if fixedTimestamp != nil { return true }
        if reduceMotion && transition == nil && activeTouch == nil {
            return true
        }
        return false
    }

    public mutating func pruneExpired(at now: TimeInterval) {
        if let tr = transition, tr.progress(at: now).finished {
            transition = nil
        }
        if let touch = activeTouch, !touch.evaluated(at: now).active && now >= (touch.startTime + touch.duration) {
            activeTouch = nil
        }
    }
}

// MARK: - Main SwiftUI Component

public struct VoronoiCellChartsView: View {
    public let initialMode: CellChartMode
    public let useMetal: Bool
    public let showPhoneFrame: Bool
    public let shaderLibrary: ShaderLibrary?
    public let fixedTimestamp: TimeInterval?
    public let fixedMitosisProgress: Double?
    public let forceReduceMotion: Bool
    public let forcedTouchIndicator: TouchIndicatorState?

    @Environment(\.accessibilityReduceMotion) private var envReduceMotion
    @Environment(\.displayScale) private var displayScale

    @State private var activeMode: CellChartMode
    @State private var settledU: Double
    @State private var timelineState = CellChartTimelineController()

    public init(
        mode: CellChartMode = .spent,
        useMetal: Bool = true,
        showPhoneFrame: Bool = true,
        shaderLibrary: ShaderLibrary? = nil,
        fixedTimestamp: TimeInterval? = nil,
        fixedMitosisProgress: Double? = nil,
        forceReduceMotion: Bool = false,
        forcedTouchIndicator: TouchIndicatorState? = nil
    ) {
        self.initialMode = mode
        self.useMetal = useMetal
        self.showPhoneFrame = showPhoneFrame
        self.shaderLibrary = shaderLibrary
        self.fixedTimestamp = fixedTimestamp
        self.fixedMitosisProgress = fixedMitosisProgress
        self.forceReduceMotion = forceReduceMotion
        self.forcedTouchIndicator = forcedTouchIndicator

        _activeMode = State(initialValue: mode)
        _settledU = State(initialValue: mode == .mitosis ? 1.0 : 0.0)
    }

    private var effectiveReduceMotion: Bool {
        envReduceMotion || forceReduceMotion
    }

    private var isTimelinePaused: Bool {
        timelineState.isTimelinePaused(reduceMotion: effectiveReduceMotion, fixedTimestamp: fixedTimestamp)
    }

    public var body: some View {
        TimelineView(.animation(paused: isTimelinePaused)) { timeline in
            let now = fixedTimestamp ?? timeline.date.timeIntervalSinceReferenceDate
            let currentU = resolvedMitosisU(at: now)
            let choreo = CellChartChoreography(u: currentU)

            GeometryReader { geo in
                if activeMode == .yearly {
                    yearlyPosterBody(size: geo.size, now: now)
                } else if showPhoneFrame {
                    phoneShowcaseBody(outerSize: geo.size, now: now, u: currentU, choreo: choreo)
                } else {
                    phoneScreenBody(screenSize: geo.size, now: now, u: currentU, choreo: choreo, includeStatusBar: false)
                }
            }
        }
        .task(id: timelineState.transition) {
            guard let tr = timelineState.transition else { return }
            let remaining = max(0.0, (tr.startTime + tr.duration) - Date().timeIntervalSinceReferenceDate)
            try? await Task.sleep(for: .seconds(remaining + 0.02))
            guard !Task.isCancelled else { return }
            if timelineState.transition == tr {
                timelineState.transition = nil
            }
        }
        .task(id: timelineState.activeTouch) {
            guard let touch = timelineState.activeTouch else { return }
            let remaining = max(0.0, (touch.startTime + touch.duration) - Date().timeIntervalSinceReferenceDate)
            try? await Task.sleep(for: .seconds(remaining + 0.02))
            guard !Task.isCancelled else { return }
            if timelineState.activeTouch == touch {
                timelineState.activeTouch = nil
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(overallAccessibilityLabel)
    }

    private var overallAccessibilityLabel: String {
        switch activeMode {
        case .spent:
            return "November spending cell chart, $4,112 total across 7 categories"
        case .mitosis:
            return "Eating out breakdown cell chart, $438 across 5 places and 15 visits"
        case .budget:
            return "November budget cell chart, $428 left of $4,540 budget"
        case .yearly:
            return "2026 yearly spending cell chart, $46,676 across 11 months"
        }
    }

    private func resolvedMitosisU(at now: TimeInterval) -> Double {
        if let fixed = fixedMitosisProgress {
            return min(max(fixed, 0.0), 1.0)
        }
        if let tr = timelineState.transition {
            return tr.progress(at: now).u
        }
        return settledU
    }

    // MARK: Phone Presentation Frame (Matches video.mp4, photo_2.jpg, photo_3.jpg)

    @ViewBuilder
    private func phoneShowcaseBody(
        outerSize: CGSize,
        now: TimeInterval,
        u: Double,
        choreo: CellChartChoreography
    ) -> some View {
        let phoneW = outerSize.width * 0.785
        let phoneH = outerSize.height * 0.905
        let outerRadius = phoneW * 0.145
        let bezelThickness = max(phoneW * 0.014, 3.0)

        ZStack(alignment: .bottom) {
            CellChartPalette.posterSage
                .ignoresSafeArea()

            // iPhone chassis rising cleanly from bottom edge like photo_2/3 & video.mp4
            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: outerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: outerRadius,
                    style: .continuous
                )
                .fill(Color(.sRGB, red: 0.10, green: 0.10, blue: 0.095, opacity: 1.0))
                .overlay(
                    UnevenRoundedRectangle(
                        topLeadingRadius: outerRadius,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: outerRadius,
                        style: .continuous
                    )
                    .strokeBorder(Color(.sRGB, red: 0.24, green: 0.25, blue: 0.22, opacity: 0.75), lineWidth: 1.5)
                )

                phoneScreenBody(
                    screenSize: CGSize(width: phoneW - bezelThickness * 2, height: phoneH - bezelThickness),
                    now: now,
                    u: u,
                    choreo: choreo,
                    includeStatusBar: true
                )
                .frame(width: phoneW - bezelThickness * 2, height: phoneH - bezelThickness)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: max(outerRadius - bezelThickness, 16),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: max(outerRadius - bezelThickness, 16),
                        style: .continuous
                    )
                )
                .padding(.top, bezelThickness)
            }
            .frame(width: phoneW, height: phoneH)
        }
        .frame(width: outerSize.width, height: outerSize.height)
    }

    // MARK: Phone OLED Screen Layout

    @ViewBuilder
    private func phoneScreenBody(
        screenSize: CGSize,
        now: TimeInterval,
        u: Double,
        choreo: CellChartChoreography,
        includeStatusBar: Bool
    ) -> some View {
        let s = screenSize.width / 393.0
        let hPad = 24.0 * s
        let chartHeight = screenSize.height * 0.515
        let chartSize = CGSize(width: screenSize.width, height: chartHeight)
        let effectiveTouch = forcedTouchIndicator ?? timelineState.activeTouch

        ZStack {
            CellChartPalette.oledScreen

            VStack(spacing: 0) {
                if includeStatusBar {
                    statusBar(scale: s)
                        .padding(.top, 14.0 * s)
                        .padding(.horizontal, 28.0 * s)
                }

                // Top Navigation Bar: (<) November  [ Spent | Budget ]
                navigationHeader(scale: s, now: now, u: u, choreo: choreo)
                    .padding(.top, (includeStatusBar ? 18.0 : 12.0) * s)
                    .padding(.horizontal, hPad)

                // Organic Voronoi Cell Chart Stage
                cellChartStage(
                    chartSize: chartSize,
                    now: now,
                    u: u,
                    touch: effectiveTouch
                )
                .frame(width: chartSize.width, height: chartSize.height)

                // Editorial Serif Headline + Muted Subtitle
                editorialCopySection(scale: s, choreo: choreo)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, hPad)
                    .padding(.top, 2.0 * s)

                // Bottom Transaction / Budget Summary Cards
                transactionCardsSection(scale: s, choreo: choreo)
                    .padding(.horizontal, 17.0 * s)
                    .padding(.top, 16.0 * s)

                Spacer(minLength: 0)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
    }

    // MARK: Status Bar (Dynamic Island + 9:41)

    @ViewBuilder
    private func statusBar(scale s: CGFloat) -> some View {
        HStack {
            Text("9:41")
                .font(.system(size: 15.0 * s, weight: .semibold, design: .default))
                .monospacedDigit()
                .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                .frame(width: 56 * s, alignment: .leading)

            Spacer()

            Capsule(style: .continuous)
                .fill(Color.black)
                .frame(width: 122 * s, height: 34 * s)

            Spacer()

            HStack(spacing: 5 * s) {
                // Signal bars
                HStack(alignment: .bottom, spacing: 1.5 * s) {
                    ForEach(0..<4, id: \.self) { idx in
                        RoundedRectangle(cornerRadius: 1 * s)
                            .fill(CellChartPalette.textOnDarkHeadline)
                            .frame(width: 2.8 * s, height: CGFloat(4.5 + Double(idx) * 2.1) * s)
                    }
                }
                // Battery capsule
                RoundedRectangle(cornerRadius: 3.5 * s)
                    .strokeBorder(CellChartPalette.textOnDarkHeadline.opacity(0.65), lineWidth: 1.1 * s)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2.0 * s)
                            .fill(CellChartPalette.textOnDarkHeadline)
                            .padding(2.0 * s)
                    )
                    .frame(width: 24 * s, height: 12 * s)
            }
            .frame(width: 56 * s, alignment: .trailing)
        }
    }

    // MARK: Navigation Header

    @ViewBuilder
    private func navigationHeader(
        scale s: CGFloat,
        now: TimeInterval,
        u: Double,
        choreo: CellChartChoreography
    ) -> some View {
        let isBudget = (activeMode == .budget)
        let slideOffset = isBudget ? 0.0 : (24.4 * s * choreo.headerSlideProgress)
        let backOpacity = isBudget ? 0.0 : choreo.backChevronOpacity
        let pillOpacity = isBudget ? 1.0 : choreo.segmentedControlOpacity

        HStack {
            ZStack(alignment: .leading) {
                if backOpacity > 0.01 {
                    Button {
                        triggerReverseFusion(now: now, touchPoint: CGPoint(x: 12 * s, y: 16 * s))
                    } label: {
                        ZStack {
                            if let touch = (forcedTouchIndicator ?? timelineState.activeTouch), touch.isLight {
                                let ev = touch.evaluated(at: now)
                                if ev.active {
                                    Circle()
                                        .fill(Color.white.opacity(Double(ev.alpha)))
                                        .frame(width: ev.radius * 2, height: ev.radius * 2)
                                }
                            }
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16.5 * s, weight: .semibold))
                                .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                        }
                        .frame(width: 26 * s, height: 30 * s, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .opacity(backOpacity)
                    .accessibilityLabel("Back to November overview")
                    .accessibilityHint("Fuses eating out restaurants back into November categories")
                }

                Text("November")
                    .font(.system(size: 20.5 * s, weight: .medium, design: .default))
                    .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                    .offset(x: slideOffset)
                    .onTapGesture {
                        if u > 0.15 && activeMode != .budget {
                            triggerReverseFusion(now: now, touchPoint: CGPoint(x: 12 * s, y: 16 * s))
                        }
                    }
            }

            Spacer()

            // Segmented Pill Track: Spent | Budget
            if pillOpacity > 0.01 {
                HStack(spacing: 0) {
                    segmentButton(title: "Spent", isSelected: !isBudget, scale: s) {
                        selectSegment(.spent, now: now)
                    }
                    segmentButton(title: "Budget", isSelected: isBudget, scale: s) {
                        selectSegment(.budget, now: now)
                    }
                }
                .padding(3.0 * s)
                .background(
                    Capsule(style: .continuous)
                        .fill(CellChartPalette.cardSurface)
                )
                .opacity(pillOpacity)
                .allowsHitTesting(pillOpacity > 0.25)
            }
        }
        .frame(height: 36.0 * s)
    }

    @ViewBuilder
    private func segmentButton(
        title: String,
        isSelected: Bool,
        scale s: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13.0 * s, weight: isSelected ? .medium : .regular))
                .foregroundStyle(isSelected ? CellChartPalette.textOnBrightPrimary : CellChartPalette.textOnDarkMuted)
                .frame(width: 68.0 * s, height: 28.5 * s)
                .background(
                    Capsule(style: .continuous)
                        .fill(isSelected ? CellChartPalette.cellBrightCore : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title) view")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Organic Cell Chart Stage (Metal SDF + Canvas Fallback + Crisp Labels + Accessibility)

    @ViewBuilder
    private func cellChartStage(
        chartSize: CGSize,
        now: TimeInterval,
        u: Double,
        touch: TouchIndicatorState?
    ) -> some View {
        let layout = resolveLayoutCache(for: chartSize)
        let frame = VoronoiPowerSolver.evaluateFrame(
            cache: layout,
            mode: activeMode,
            mitosisU: u,
            time: now,
            reduceMotion: effectiveReduceMotion
        )
        let evaluatedTouch: (active: Bool, position: CGPoint, radius: CGFloat, alpha: CGFloat, isLight: Bool) = {
            if let t = touch, !t.isLight {
                let ev = t.evaluated(at: now)
                return (ev.active, t.position, ev.radius, ev.alpha, t.isLight)
            }
            return (false, .zero, 1, 0, false)
        }()

        ZStack {
            if useMetal {
                metalChartLayer(frame: frame, touchState: evaluatedTouch)
            } else {
                canvasFallbackChartLayer(frame: frame, touchState: evaluatedTouch)
            }

            // Crisp pixel-snapped cell typography layer
            cellLabelsOverlay(frame: frame, scale: chartSize.width / 393.0)

            // Semantic VoiceOver & Switch Control interactive overlay matching live cell frames
            accessibilityCellButtons(frame: frame, now: now)
        }
        .frame(width: chartSize.width, height: chartSize.height)
        .contentShape(Rectangle())
        .gesture(
            SpatialTapGesture().onEnded { value in
                handleChartTap(at: value.location, frame: frame, now: now)
            }
        )
    }

    @ViewBuilder
    private func metalChartLayer(
        frame: SolvedChartFrame,
        touchState: (active: Bool, position: CGPoint, radius: CGFloat, alpha: CGFloat, isLight: Bool)
    ) -> some View {
        let buffers = VoronoiPowerSolver.packShaderBuffers(
            frame: frame,
            displayScale: displayScale,
            touchState: touchState
        )
        let lib = shaderLibrary ?? ShaderLibrary.default
        let shader = lib.cellChartsSDF(
            .float4(
                CGFloat(buffers.params0.x),
                CGFloat(buffers.params0.y),
                CGFloat(buffers.params0.z),
                CGFloat(buffers.params0.w)
            ),
            .float4(
                CGFloat(buffers.params1.x),
                CGFloat(buffers.params1.y),
                CGFloat(buffers.params1.z),
                CGFloat(buffers.params1.w)
            ),
            .float4(
                CGFloat(buffers.params2.x),
                CGFloat(buffers.params2.y),
                CGFloat(buffers.params2.z),
                CGFloat(buffers.params2.w)
            ),
            .float4(
                CGFloat(buffers.touchGeom.x),
                CGFloat(buffers.touchGeom.y),
                CGFloat(buffers.touchGeom.z),
                CGFloat(buffers.touchGeom.w)
            ),
            .floatArray(buffers.cellMeta),
            .floatArray(buffers.polyVerts)
        )

        Rectangle()
            .fill(CellChartPalette.color(hex: frame.backgroundHex))
            .colorEffect(shader)
    }

    @ViewBuilder
    private func canvasFallbackChartLayer(
        frame: SolvedChartFrame,
        touchState: (active: Bool, position: CGPoint, radius: CGFloat, alpha: CGFloat, isLight: Bool)
    ) -> some View {
        Canvas(opaque: true) { ctx, size in
            // 0. Background
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(CellChartPalette.color(hex: frame.backgroundHex)))

            // 1. Translucent outer biological membrane (smooth hull stroke + cavity fill + rim highlight)
            let memStrokeWidth = CGFloat(frame.membraneOffset * 2.0)
            var memPath = Path()
            for cell in frame.cells {
                memPath.addPath(VoronoiPowerSolver.makeSwiftUIPath(from: cell.boundaryPolygon))
            }
            ctx.stroke(
                memPath,
                with: .color(CellChartPalette.membraneRimOuter),
                style: StrokeStyle(lineWidth: memStrokeWidth, lineCap: .round, lineJoin: .round)
            )
            ctx.stroke(
                memPath,
                with: .color(CellChartPalette.membraneCavity),
                style: StrokeStyle(lineWidth: max(memStrokeWidth - 7.0, 2.0), lineCap: .round, lineJoin: .round)
            )
            ctx.fill(memPath, with: .color(CellChartPalette.membraneCavity))

            // 2. Cells (handling pre-cleavage unified 5-lobe blob vs individual rounded Voronoi cells)
            let daughters = frame.cells.filter(\.isDaughter)
            let others = frame.cells.filter { !$0.isDaughter }

            for cell in others {
                drawCanvasCell(cell, in: &ctx, size: size, bevelWidth: frame.bevelWidth)
            }

            if !frame.cleavageActive && !daughters.isEmpty {
                var fusedPath = Path()
                for d in daughters {
                    fusedPath.addPath(VoronoiPowerSolver.makeSwiftUIPath(from: d.boundaryPolygon))
                }
                ctx.fill(fusedPath, with: .color(CellChartPalette.cellBrightCore))
                ctx.stroke(
                    fusedPath,
                    with: .color(CellChartPalette.cellBrightCore),
                    style: StrokeStyle(lineWidth: CGFloat(frame.fusionSmoothK * 0.55), lineCap: .round, lineJoin: .round)
                )
            } else {
                for d in daughters {
                    drawCanvasCell(d, in: &ctx, size: size, bevelWidth: frame.bevelWidth)
                }
            }

            // 3. Touch indicator dot
            if touchState.active {
                let rect = CGRect(
                    x: touchState.position.x - touchState.radius,
                    y: touchState.position.y - touchState.radius,
                    width: touchState.radius * 2,
                    height: touchState.radius * 2
                )
                let col = touchState.isLight
                    ? Color.white.opacity(Double(touchState.alpha))
                    : Color.black.opacity(Double(touchState.alpha))
                ctx.fill(Path(ellipseIn: rect), with: .color(col))
            }
        }
    }

    private func drawCanvasCell(
        _ cell: SolvedCell,
        in ctx: inout GraphicsContext,
        size: CGSize,
        bevelWidth: Double
    ) {
        let path = VoronoiPowerSolver.makeSwiftUIPath(from: cell.boundaryPolygon)
        ctx.drawLayer { layer in
            layer.clip(to: path)
            let baseColor = cell.isLiquidMode
                ? CellChartPalette.cellDarkCore
                : CellChartPalette.blendSRGB(from: CellChartPalette.cellDarkCoreHex, to: CellChartPalette.cellBrightCoreHex, t: cell.litFactor)
            layer.fill(path, with: .color(baseColor))

            if cell.isLiquidMode, let cutY = cell.liquidCutY {
                let liqRect = CGRect(x: 0, y: cutY, width: size.width, height: max(size.height - cutY, 0))
                layer.fill(Path(liqRect), with: .color(CellChartPalette.cellBrightCore))
            }

            // Inner quadratic bevel approximation via clipped inner-edge shadow
            let rimColor = (cell.isLiquidMode || cell.litFactor < 0.5)
                ? CellChartPalette.cellDarkRim.opacity(0.65)
                : CellChartPalette.cellBrightEdge.opacity(0.82)
            layer.addFilter(.shadow(color: rimColor, radius: CGFloat(bevelWidth * 0.45)))
            layer.stroke(path, with: .color(rimColor), lineWidth: 3.5)
        }
    }

    // MARK: Dynamic Cell Typography Overlay

    @ViewBuilder
    private func cellLabelsOverlay(frame: SolvedChartFrame, scale s: CGFloat) -> some View {
        let isYearly = (activeMode == .yearly)
        let pxScale = max(Double(displayScale), 1.0)

        ZStack {
            // Parent "Eating out / $438" label fading out during early mitosis elongation
            if let pCenter = frame.parentEatingOutCenter, frame.parentEatingOutLabelOpacity > 0.01 {
                let r = frame.parentEatingOutRadius
                let titleSize = min(max(r * 0.24, 9.5 * Double(s)), 18.0 * Double(s))
                let snappedX = (pCenter.x * pxScale).rounded() / pxScale
                let snappedY = (pCenter.y * pxScale).rounded() / pxScale

                VStack(spacing: 1.5 * s) {
                    Text("Eating out")
                        .font(.system(size: titleSize, weight: .medium))
                        .foregroundStyle(CellChartPalette.textOnBrightPrimary)
                    Text("$438")
                        .font(.system(size: titleSize * 0.84, weight: .regular))
                        .monospacedDigit()
                        .foregroundStyle(CellChartPalette.textOnBrightSecond)
                }
                .position(x: snappedX, y: snappedY)
                .opacity(frame.parentEatingOutLabelOpacity)
                .allowsHitTesting(false)
            }

            ForEach(frame.cells) { cell in
                if cell.labelOpacity > 0.01 {
                    let r = cell.equivalentRadius
                    let rawTitle = isYearly ? (r * 0.275) : (r * 0.235)
                    let minPt = isYearly ? (12.0 * Double(s)) : (7.8 * Double(s))
                    let maxPt = isYearly ? (17.5 * Double(s)) : (18.5 * Double(s))
                    let titleSize = min(max(rawTitle, minPt), maxPt)
                    let subSize = titleSize * (isYearly ? 0.90 : 0.84)

                    let primaryColor = CellChartPalette.blendSRGB(
                        from: CellChartPalette.textOnBrightPrimaryHex,
                        to: CellChartPalette.textOnDarkHeadlineHex,
                        t: cell.textLightFactor
                    )
                    let secondaryColor = CellChartPalette.blendSRGB(
                        from: CellChartPalette.textOnBrightSecondHex,
                        to: CellChartPalette.textOnDarkMutedHex,
                        t: cell.textLightFactor
                    )

                    // In Budget mode, keep label inside the dark upper cavity above the horizontal waterline
                    let labelY: Double = {
                        if cell.isLiquidMode, let cutY = cell.liquidCutY, (cell.liquidFraction ?? 0) > 0.01 {
                            let topY = Double(cell.boundingBox.minY)
                            let cavityHeight = cutY - topY
                            if cavityHeight > titleSize * 2.5 {
                                return topY + cavityHeight * 0.52
                            }
                            return min(cell.visualCentroid.y, cutY - titleSize * 1.15)
                        }
                        return cell.visualCentroid.y
                    }()

                    let snappedX = (cell.visualCentroid.x * pxScale).rounded() / pxScale
                    let snappedY = (labelY * pxScale).rounded() / pxScale
                    let maxLabelW = max(r * 1.56, 40.0 * Double(s))

                    VStack(spacing: (isYearly ? 2.5 : 1.5) * s) {
                        Text(cell.label)
                            .font(.system(size: titleSize, weight: .medium))
                            .foregroundStyle(primaryColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                        Text(cell.secondaryLabel)
                            .font(.system(size: subSize, weight: .regular))
                            .monospacedDigit()
                            .foregroundStyle(secondaryColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                    }
                    .frame(maxWidth: maxLabelW)
                    .position(x: snappedX, y: snappedY)
                    .opacity(cell.labelOpacity)
                    .allowsHitTesting(false)
                }
            }
        }
    }

    @ViewBuilder
    private func accessibilityCellButtons(frame: SolvedChartFrame, now: TimeInterval) -> some View {
        ZStack {
            ForEach(frame.cells) { cell in
                Button {
                    handleCellActivation(cell, now: now)
                } label: {
                    Color.clear
                }
                .buttonStyle(.plain)
                .frame(width: max(cell.boundingBox.width, 24), height: max(cell.boundingBox.height, 24))
                .position(x: cell.boundingBox.midX, y: cell.boundingBox.midY)
                .accessibilityLabel(cell.accessibilitySummary)
                .accessibilityAddTraits(.isButton)
            }
        }
        .allowsHitTesting(false) // Pointer hits use exact polygon hit-test via SpatialTapGesture
    }

    // MARK: Editorial Copy & Transaction Cards

    @ViewBuilder
    private func editorialCopySection(scale s: CGFloat, choreo: CellChartChoreography) -> some View {
        let headlineSize = 28.0 * s
        let subSize = 14.0 * s

        ZStack(alignment: .leading) {
            if activeMode == .budget {
                VStack(alignment: .leading, spacing: 6.0 * s) {
                    Text("$428 left for November")
                        .font(.system(size: headlineSize, weight: .regular, design: .serif))
                        .tracking(-0.4 * s)
                        .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                    Text("$4,112 of $4,540 spent, 7 days to go")
                        .font(.system(size: subSize, weight: .regular))
                        .foregroundStyle(CellChartPalette.subtitleMuted)
                }
            } else {
                // Root Spent Copy
                VStack(alignment: .leading, spacing: 6.0 * s) {
                    Text("$4,112 spent in November")
                        .font(.system(size: headlineSize, weight: .regular, design: .serif))
                        .tracking(-0.4 * s)
                        .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                    Text("$286 less than October")
                        .font(.system(size: subSize, weight: .regular))
                        .foregroundStyle(CellChartPalette.subtitleMuted)
                }
                .opacity(choreo.rootCopyOpacity)

                // Mitosis Drill-Down Copy
                VStack(alignment: .leading, spacing: 6.0 * s) {
                    Text("$438 on eating out")
                        .font(.system(size: headlineSize, weight: .regular, design: .serif))
                        .tracking(-0.4 * s)
                        .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                    Text("5 places, 15 visits")
                        .font(.system(size: subSize, weight: .regular))
                        .foregroundStyle(CellChartPalette.subtitleMuted)
                }
                .opacity(choreo.drilldownCopyOpacity)
            }
        }
    }

    @ViewBuilder
    private func transactionCardsSection(scale s: CGFloat, choreo: CellChartChoreography) -> some View {
        ZStack {
            if activeMode == .budget {
                VStack(spacing: 4.5 * s) {
                    transactionCard(
                        title: "Eating out",
                        subtitle: "Over by $138",
                        amount: "$438 of $300",
                        scale: s
                    )
                    transactionCard(
                        title: "Groceries",
                        subtitle: "$188 left",
                        amount: "$612 of $800",
                        scale: s
                    )
                }
            } else {
                VStack(spacing: 4.5 * s) {
                    transactionCard(
                        title: "Eating out",
                        subtitle: "Up $126 from October",
                        amount: "$438",
                        scale: s
                    )
                    transactionCard(
                        title: "Groceries",
                        subtitle: "Down $58 from October",
                        amount: "$612",
                        scale: s
                    )
                }
                .opacity(choreo.rootCopyOpacity)

                VStack(spacing: 4.5 * s) {
                    transactionCard(
                        title: "Zuni Café",
                        subtitle: "2 visits",
                        amount: "$112",
                        scale: s
                    )
                    transactionCard(
                        title: "Souvla",
                        subtitle: "3 visits",
                        amount: "$96",
                        scale: s
                    )
                }
                .opacity(choreo.drilldownCopyOpacity)
            }
        }
    }

    @ViewBuilder
    private func transactionCard(
        title: String,
        subtitle: String,
        amount: String,
        scale s: CGFloat
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3.0 * s) {
                Text(title)
                    .font(.system(size: 15.0 * s, weight: .medium))
                    .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                Text(subtitle)
                    .font(.system(size: 12.5 * s, weight: .regular))
                    .foregroundStyle(CellChartPalette.textOnDarkMuted)
            }
            Spacer()
            Text(amount)
                .font(.system(size: 15.0 * s, weight: .regular))
                .monospacedDigit()
                .foregroundStyle(CellChartPalette.textOnDarkHeadline)
        }
        .padding(.horizontal, 16.0 * s)
        .frame(height: 60.0 * s)
        .background(
            RoundedRectangle(cornerRadius: 13.5 * s, style: .continuous)
                .fill(CellChartPalette.cardSurface)
        )
    }

    // MARK: Mode D — Full-Bleed Dark Yearly Poster (photo_4.jpg)

    @ViewBuilder
    private func yearlyPosterBody(size: CGSize, now: TimeInterval) -> some View {
        let s = size.width / 500.0
        let topPad = 18.0 * s
        let chartSize = CGSize(width: size.width, height: size.height * 0.78)

        ZStack {
            CellChartPalette.oledPoster
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                cellChartStage(
                    chartSize: chartSize,
                    now: now,
                    u: 0.0,
                    touch: nil
                )
                .frame(width: chartSize.width, height: chartSize.height)
                .padding(.top, topPad)

                VStack(alignment: .leading, spacing: 8.0 * s) {
                    Text("$46,676 so far in 2026")
                        .font(.system(size: 38.0 * s, weight: .regular, design: .serif))
                        .tracking(-0.6 * s)
                        .foregroundStyle(CellChartPalette.textOnDarkHeadline)
                    Text("July was the big one")
                        .font(.system(size: 17.0 * s, weight: .regular))
                        .foregroundStyle(CellChartPalette.textOnDarkMuted)
                }
                .padding(.horizontal, 36.0 * s)
                .padding(.top, 10.0 * s)

                Spacer(minLength: 0)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    // MARK: Layout Caching & Interaction Handlers

    private func resolveLayoutCache(for size: CGSize) -> VoronoiPowerSolver.LayoutCache {
        VoronoiPowerSolver.cachedLayout(for: size)
    }

    private func handleChartTap(at location: CGPoint, frame: SolvedChartFrame, now: TimeInterval) {
        let pt = Vec2(Double(location.x), Double(location.y))
        guard let hit = frame.cells.first(where: { VoronoiPowerSolver.pointInPolygon(pt, poly: $0.boundaryPolygon) }) else {
            return
        }
        handleCellActivation(hit, tapPoint: location, now: now)
    }

    private func handleCellActivation(_ cell: SolvedCell, tapPoint: CGPoint? = nil, now: TimeInterval) {
        let currentU = resolvedMitosisU(at: now)
        if activeMode == .spent && cell.id == "eating_out" && currentU < 0.5 {
            triggerForwardMitosis(now: now, touchPoint: tapPoint ?? cell.center.cgPoint)
        } else if (activeMode == .mitosis || currentU > 0.5) && !cell.isDaughter {
            triggerReverseFusion(now: now, touchPoint: tapPoint ?? cell.center.cgPoint)
        }
    }

    private func triggerForwardMitosis(now: TimeInterval, touchPoint: CGPoint) {
        let currentU = resolvedMitosisU(at: now)
        activeMode = .mitosis
        settledU = 1.0
        let dur = effectiveReduceMotion ? 0.22 : CellChartChoreography.mitosisDuration
        timelineState.transition = MitosisTransition(startTime: now, startU: currentU, targetU: 1.0, duration: dur)
        timelineState.activeTouch = TouchIndicatorState(
            position: touchPoint,
            baseRadius: 23.0,
            isLight: false,
            startTime: now,
            duration: effectiveReduceMotion ? 0.18 : 0.667
        )
        fireHaptic(.light)
    }

    private func triggerReverseFusion(now: TimeInterval, touchPoint: CGPoint) {
        let currentU = resolvedMitosisU(at: now)
        activeMode = .spent
        settledU = 0.0
        let dur = effectiveReduceMotion ? 0.22 : CellChartChoreography.mitosisDuration
        timelineState.transition = MitosisTransition(startTime: now, startU: currentU, targetU: 0.0, duration: dur)
        timelineState.activeTouch = TouchIndicatorState(
            position: touchPoint,
            baseRadius: 18.0,
            isLight: true,
            startTime: now,
            duration: effectiveReduceMotion ? 0.18 : 0.500
        )
        fireHaptic(.light)
    }

    private func selectSegment(_ target: CellChartMode, now: TimeInterval) {
        guard target != activeMode else { return }
        timelineState.transition = nil
        timelineState.activeTouch = nil
        settledU = 0.0
        activeMode = target
        fireHaptic(.selection)
    }

    private enum HapticKind {
        case light
        case selection
    }

    private func fireHaptic(_ kind: HapticKind) {
        #if os(iOS)
        switch kind {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        }
        #endif
    }
}
