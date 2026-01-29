//
//  ContentView.swift
//  spin-the-wheel
//
//  Created by Ben on 1/28/26.
//

import SwiftUI
import Combine
import UIKit

struct ContentView: View {
    @StateObject private var model = AppModel()
    @StateObject private var motion = MotionManager()

    @State private var showAlert = false
    @State private var selectedText: String = ""
    @State private var showingEditor = false
    @State private var previousBoundary: Int? = nil
    private let impactGenerator = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                GeometryReader { geo in
                    let size = min(geo.size.width, geo.size.height)
                    ZStack {
                        WheelView(entries: model.entries, rotationAngle: motion.yawAngle)
                            .frame(width: size, height: size)
                            .accessibilityLabel("Spinning wheel")

                        // Indicator at top to show the selection direction
                        TriangleIndicator()
                            .fill(.primary)
                            .frame(width: size * 0.06, height: size * 0.06)
                            .offset(y: -size * 0.55)
                            .accessibilityHidden(true)
                        
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                }
                .aspectRatio(1, contentMode: .fit)

                HStack(spacing: 32) {
                    Button {
                        if let hit = currentEntry() {
                            selectedText = hit.text
                            showAlert = true
                        }
                    } label: {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.system(size: 44))
                    }
                    .accessibilityLabel("Reveal selection")

                    Button {
                        showingEditor = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 44))
                    }
                    .accessibilityLabel("Edit entries")
                }
                .padding(.bottom)
            }
            .padding()
            .sheet(isPresented: $showingEditor) {
                EditEntriesView(model: model)
            }
            .alert("You landed on", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(selectedText)
            }
        }
        .task {
            impactGenerator.prepare()
            await motion.start()
        }
        .onChange(of: motion.yawAngle) { _, _ in
            guard !model.entries.isEmpty else { return }
            let sliceAngle = (2 * .pi) / Double(model.entries.count)
            // Normalize the inverse angle to [0, 2π) because the indicator is fixed at the top.
            let angle = (-motion.yawAngle).truncatingRemainder(dividingBy: .pi * 2)
            let normalized = angle >= 0 ? angle : (angle + .pi * 2)
            // Boundary index is which boundary (multiple of sliceAngle) the indicator has crossed.
            let boundary = Int(floor(normalized / sliceAngle)) % model.entries.count
            if previousBoundary != boundary {
                impactGenerator.impactOccurred()
                previousBoundary = boundary
            }
        }
        .onDisappear { motion.stop() }
    }

    private func currentEntry() -> WheelEntry? {
        guard !model.entries.isEmpty else { return nil }
        // Use the inverse of the wheel's rotation because the indicator is fixed at the top.
        // Normalize angle to [0, 2π). Top is 0 radians.
        let angle = (-motion.yawAngle).truncatingRemainder(dividingBy: .pi * 2)
        let normalized = angle >= 0 ? angle : (angle + .pi * 2)
        let sliceAngle = (2 * .pi) / Double(model.entries.count)
        // Pick the segment currently under the indicator by using boundary-based indexing.
        let index = Int(floor(normalized / sliceAngle)) % model.entries.count
        return model.entries[index]
    }
}

#Preview {
    ContentView()
}
