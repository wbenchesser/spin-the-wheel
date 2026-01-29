import SwiftUI

struct PieChart: View {
    let entries: [WheelEntry]

    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let radius = min(proxy.size.width, proxy.size.height) / 2

            Canvas { context, size in
                guard !entries.isEmpty else { return }

                // Compute a uniform font size that fits the longest entry inside a slice
                let total = max(entries.count, 1)
                let sliceAngle = (2.0 * Double.pi) / Double(total)

                // Define radial layout constraints so text remains inside the circle
                let radialStart: CGFloat = radius * 0.25      // start a bit away from center
                let radialEnd: CGFloat = radius * 0.95        // leave some margin from the edge
                let availableRadial = max(0, radialEnd - radialStart)

                // Tangential space available at the label's radius (perpendicular to radial direction)
                let rText = (radialStart + radialEnd) / 2
                let availableTangential = max(0, 2 * rText * CGFloat(sin(sliceAngle / 2.0)) - 8) // subtract small padding

                // Binary search a font size that allows the longest label to fit within both constraints
                let longest = entries.map { $0.text }.max(by: { $0.count < $1.count }) ?? ""
                var low: CGFloat = 6
                var high: CGFloat = max(12, radius * 0.22)
                var best: CGFloat = low
                for _ in 0..<14 {
                    let mid = (low + high) / 2
                    var attributed = AttributedString(longest)
                    attributed.font = .system(size: mid, weight: .semibold)
                    let resolved = context.resolve(Text(attributed))
                    let measured = resolved.measure(in: CGSize(width: 999, height: 999))

                    if measured.width <= availableRadial && measured.height <= availableTangential {
                        best = mid
                        low = mid
                    } else {
                        high = mid
                    }
                }
                let uniformFontSize = best

                var startAngle = -Double.pi / 2 // start at top

                for entry in entries {
                    let endAngle = startAngle + sliceAngle

                    // Build path for slice
                    var path = Path()
                    path.addArc(
                        center: center,
                        radius: radius,
                        startAngle: .radians(startAngle),
                        endAngle: .radians(endAngle),
                        clockwise: false
                    )
                    path.addLine(to: center)
                    path.closeSubpath()

                    // Fill slice color
                    context.fill(path, with: .color(entry.color))

                    // Text layout: draw radially from center toward outer edge within the slice
                    let mid = (startAngle + endAngle) / 2

                    var attributed = AttributedString(entry.text)
                    attributed.font = .system(size: uniformFontSize, weight: .semibold)
                    attributed.foregroundColor = .white
                    let resolved = context.resolve(Text(attributed))
                    let measured = resolved.measure(in: CGSize(width: 999, height: 999))

                    // Build a transform: translate to center, rotate to slice mid-angle, then translate along radius
                    var transform = CGAffineTransform.identity
                    transform = transform.translatedBy(x: center.x, y: center.y)
                    transform = transform.rotated(by: CGFloat(mid))

                    // Position text so its leading edge starts near center and extends outward
                    let textPosition = CGPoint(x: radialStart, y: -measured.height / 2)

                    // Apply transform to context and draw using .topLeading anchor at transformed origin
                    context.concatenate(transform)
                    context.draw(resolved, at: textPosition, anchor: .topLeading)

                    // Reset transform by applying the inverse so subsequent slices aren't affected
                    context.concatenate(transform.inverted())

                    startAngle = endAngle
                }
            }
        }
    }
}
