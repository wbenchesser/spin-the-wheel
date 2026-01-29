import SwiftUI

struct WheelView: View {
    let entries: [WheelEntry]
    // rotationAngle is the device yaw (radians). We invert so wheel appears stationary relative to world.
    let rotationAngle: Double

    var body: some View {
        ZStack {
            if entries.isEmpty {
                Circle()
                    .fill(.quaternary)
                Text("Add entries to begin")
                    .foregroundStyle(.secondary)
            } else {
                PieChart(entries: entries)
                    .rotationEffect(.radians(rotationAngle))
                    .animation(.interactiveSpring(), value: rotationAngle)
                    .overlay(Circle().stroke(.secondary.opacity(0.3), lineWidth: 1))
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
