import SwiftUI
import Combine

final class AppModel: ObservableObject {
    @Published var entries: [WheelEntry]

    init(entries: [WheelEntry] = AppModel.defaultEntries) {
        self.entries = entries
    }

    static var defaultEntries: [WheelEntry] {
        let defaults = [
            "Go for a walk",
            "Read a book",
            "Try a new recipe",
            "Call a friend",
            "Meditate",
            "Watch a movie"
        ]
        return defaults.enumerated().map { index, text in
            WheelEntry(text: text, color: Color.hues[index % Color.hues.count])
        }
    }

    func addEntry(text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let color = Color.hues[entries.count % Color.hues.count]
        entries.append(WheelEntry(text: text, color: color))
    }
}

extension Color {
    static let hues: [Color] = [
        .red, .orange, .yellow, .green, .mint, .teal, .cyan, .blue, .indigo, .purple, .pink
    ]
}
