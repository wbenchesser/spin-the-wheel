import SwiftUI

struct EditEntriesView: View {
    @ObservedObject var model: AppModel
    @State private var newText: String = ""

    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(model.entries) { entry in
                        HStack {
                            Circle().fill(entry.color).frame(width: 12, height: 12)
                            Text(entry.text)
                        }
                    }
                    .onDelete { indexSet in
                        model.entries.remove(atOffsets: indexSet)
                    }
                }
                .listStyle(.insetGrouped)

                HStack(spacing: 8) {
                    TextField("New entry", text: $newText)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.done)
                        .onSubmit(add)

                    Button("Add", action: add)
                        .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Edit Entries")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func add() {
        let text = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        model.addEntry(text: text)
        newText = ""
    }

    @Environment(\.dismiss) private var dismiss
}
