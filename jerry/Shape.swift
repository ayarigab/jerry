//
//  Shape.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import AppKit

enum Shape {
    private static let sampleCount = 64
    // Other common ways of writing J: narrower, deeper hook, and with a top bar.
    static let jVariants: [[Double]] = [
        [(0.58, 0.75), (0.58, 0.35), (0.54, 0.26), (0.48, 0.26), (0.44, 0.34)],
        [(0.60, 0.75), (0.60, 0.40), (0.55, 0.28), (0.47, 0.25), (0.40, 0.30), (0.37, 0.45)],
        [(0.42, 0.75), (0.62, 0.75), (0.62, 0.38), (0.54, 0.26), (0.44, 0.30), (0.40, 0.40)]
    ].compactMap { normalize($0.map { CGPoint(x: $0.0, y: $0.1) }) }

    static func normalize(_ path: [CGPoint]) -> [Double]? {
        guard var last = path.first else { return nil }
        let total = zip(path, path.dropFirst()).reduce(CGFloat(0)) { $0 + hypot($1.1.x - $1.0.x, $1.1.y - $1.0.y) }
        guard total > 0.15 else { return nil }

        let gap = total / CGFloat(sampleCount - 1)
        var resampled = [last]
        var carried: CGFloat = 0

        for p in path.dropFirst() {
            var current = last
            var d = hypot(p.x - current.x, p.y - current.y)
            while d > 0.0001, carried + d >= gap, resampled.count < sampleCount {
                let t = (gap - carried) / d
                current = CGPoint(x: current.x + t * (p.x - current.x), y: current.y + t * (p.y - current.y))
                resampled.append(current)
                d = hypot(p.x - current.x, p.y - current.y)
                carried = 0
            }
            carried += d
            last = p
        }
        while resampled.count < sampleCount { resampled.append(last) }

        let xs = resampled.map(\.x)
        let ys = resampled.map(\.y)
        let minX = xs.min() ?? 0, maxX = xs.max() ?? 0
        let minY = ys.min() ?? 0, maxY = ys.max() ?? 0
        let cx = (minX + maxX) * 0.5
        let cy = (minY + maxY) * 0.5
        let scale = max(maxX - minX, maxY - minY, 0.001)

        return resampled.flatMap { [Double(($0.x - cx) / scale), Double(($0.y - cy) / scale)] }
    }

    /// Compares two normalized shapes with small cyclic start-shift tolerance
    /// so drawing a closed shape from a slightly different anchor still matches.
    static func score(_ a: [Double], _ b: [Double]) -> Double {
        let expected = sampleCount * 2
        guard a.count == expected, b.count == expected else { return .infinity }

        let maxShift = 6 // up to +/- 6 samples (~9% of stroke)
        var best = Double.infinity

        for shift in -maxShift...maxShift {
            var sum = 0.0
            for i in 0..<sampleCount {
                let j = min(max(i + shift, 0), sampleCount - 1)   // strokes are open, so never wrap
                let dx = a[i * 2] - b[j * 2]
                let dy = a[i * 2 + 1] - b[j * 2 + 1]
                sum += hypot(dx, dy)
            }
            best = min(best, sum / Double(sampleCount))
        }
        return best
    }
}
