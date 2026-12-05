import SwiftUI
import UniformTypeIdentifiers

struct TodoRowView: View {
    @ObservedObject var store: TodoStore
    let item: TodoItem
    var isHighlighted: Bool
    var onOpen: () -> Void

    @State private var isCompleting = false

    var body: some View {
        HStack(spacing: 8) {
            Button(action: complete) {
                ZStack {
                    Circle()
                        .strokeBorder(Theme.inkTertiary.opacity(0.7), lineWidth: 1)
                        .frame(width: 16, height: 16)
                    if isCompleting {
                        Image(systemName: "checkmark")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(Theme.ink)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 20, height: 22)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(L10n.complete(store.language))

            Button(action: onOpen) {
                HStack(spacing: 6) {
                    Text(item.title)
                        .font(Theme.bodyFont)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .strikethrough(isCompleting)
                    Spacer(minLength: 4)
                    if item.hasNotes {
                        Image(systemName: "text.alignleft")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(Theme.inkTertiary)
                    }
                    if let label = DateLabel.short(item.dueDate, language: store.language) {
                        HStack(spacing: 3) {
                            Image(systemName: "calendar")
                                .font(.system(size: 9))
                            Text(label)
                                .font(Theme.captionFont)
                        }
                        .foregroundStyle(DateLabel.isOverdue(item.dueDate) ? Theme.roseSoft : Theme.inkTertiary)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: Theme.rowRadius, style: .continuous)
                .fill(isHighlighted ? Color.white.opacity(0.55) : Color.white.opacity(0.0))
        )
        .opacity(isCompleting ? 0.45 : 1)
        .onDrag {
            NSItemProvider(object: item.id.uuidString as NSString)
        }
    }

    private func complete() {
        guard !isCompleting else { return }
        withAnimation(.easeInOut(duration: 0.18)) {
            isCompleting = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            store.complete(id: item.id)
        }
    }
}

struct QuadrantDropDelegate: DropDelegate {
    let store: TodoStore
    let quadrant: Quadrant
    let targetIndex: Int

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: [.plainText, .text])
    }

    func performDrop(info: DropInfo) -> Bool {
        Self.perform(info: info, store: store, quadrant: quadrant, targetIndex: targetIndex)
    }

    static func perform(info: DropInfo, store: TodoStore, quadrant: Quadrant, targetIndex: Int) -> Bool {
        let providers = info.itemProviders(for: [.plainText, .text])
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: "public.utf8-plain-text", options: nil) { data, _ in
            let raw: String?
            if let data = data as? Data {
                raw = String(data: data, encoding: .utf8)
            } else if let str = data as? String {
                raw = str
            } else if let str = data as? NSString {
                raw = str as String
            } else {
                raw = nil
            }
            guard let raw, let id = UUID(uuidString: raw.trimmingCharacters(in: .whitespacesAndNewlines)) else { return }
            DispatchQueue.main.async {
                store.move(id: id, to: quadrant, at: targetIndex)
            }
        }
        return true
    }
}
