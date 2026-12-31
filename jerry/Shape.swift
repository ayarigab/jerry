//
//  Shape.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import AppKit

enum Shape {
    static func normalize(_ path: [CGPoint]) -> [Double]? {
        guard var last = path.first else { return nil }
        let total = zip(path, path.dropFirst()).reduce(0) { $0 + distance($1.0, $1.1) }
        guard total > 0.25 else { return nil }
        let gap = total / 63
        var out = [last]
        var carried: CGFloat = 0
        for p in path.dropFirst() {
            var d = distance(last, p)
            while d > 0, carried + d >= gap, out.count < 64 {
                let t = (gap - carried) / d
                last = CGPoint(x: last.x + t * (p.x - last.x), y: last.y + t * (p.y - last.y))
                out.append(last)
                d = distance(last, p)
                carried = 0
            }
            carried += d
            last = p
        }
        while out.count < 64 { out.append(last) }
        let xs = out.map(\.x), ys = out.map(\.y)
        let w = xs.max()! - xs.min()!, h = ys.max()! - ys.min()!
        let cx = xs.min()! + w / 2, cy = ys.min()! + h / 2
        let size = max(w, h, 0.001)
        return out.flatMap { [Double(($0.x - cx) / size), Double(($0.y - cy) / size)] }
    }

    static func score(_ a: [Double], _ b: [Double]) -> Double {
        guard a.count == 128, b.count == 128 else { return .infinity }
        return stride(from: 0, to: 128, by: 2).reduce(0) { $0 + hypot(a[$1] - b[$1], a[$1 + 1] - b[$1 + 1]) } / 64
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
}
