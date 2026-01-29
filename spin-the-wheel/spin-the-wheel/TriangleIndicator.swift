import SwiftUI

struct TriangleIndicator: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Downward-pointing triangle: base along the top, tip at bottom center
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))     // top-left
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))  // top-right
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))  // bottom-center (tip)
        p.closeSubpath()
        return p
    }
}
