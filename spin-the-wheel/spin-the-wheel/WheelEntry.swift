import SwiftUI

struct WheelEntry: Identifiable, Equatable {
    let id: UUID
    var text: String
    var color: Color

    init(id: UUID = UUID(), text: String, color: Color) {
        self.id = id
        self.text = text
        self.color = color
    }
}
