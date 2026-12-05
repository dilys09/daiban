import SwiftUI
import UniformTypeIdentifiers

struct QuadrantView: View {
    @ObservedObject var store: TodoStore
    let quadrant: Quadrant
    var highlightID: UUID?
    var onOpen: (UUID) -> Void
    var onRequestAdd: () -> Void

    var items: [TodoItem] { store.activeItems(in: quadrant) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Capsule(style: .continuous)
                    .fill(quadrant.tint.opacity(0.9))
                    .frame(width: 3, height: 13)
                Text(quadrant.localizedTitle(store.language))
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.ink.opacity(0.92))
                    .tracking(0.2)
                Spacer(minLength: 0)
            }

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 3) {
                    if items.isEmpty {
                        Text(L10n.emptyQuadrant(store.language))
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.inkTertiary.opacity(0.75))
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        TodoRowView(
                            store: store,
                            item: item,
                            isHighlighted: highlightID == item.id,
                            onOpen: { onOpen(item.id) }
                        )
                        .onDrop(of: [.text, .plainText], delegate: QuadrantDropDelegate(
                            store: store,
                            quadrant: quadrant,
                            targetIndex: index
                        ))
                    }
                }
                .padding(.vertical, 2)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 8)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture(perform: onRequestAdd)
                .help(L10n.addHere(store.language))
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            ZStack {
                FrostedBackdrop(material: .underWindowBackground, blending: .behindWindow)
                Theme.cream.opacity(0.18)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous)
                .strokeBorder(quadrant.tint.opacity(0.38), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 8, y: 2)
        .contentShape(RoundedRectangle(cornerRadius: Theme.tileRadius, style: .continuous))
        .onTapGesture {
            if items.isEmpty {
                onRequestAdd()
            }
        }
        .onDrop(of: [.text, .plainText], delegate: QuadrantDropDelegate(
            store: store,
            quadrant: quadrant,
            targetIndex: items.count
        ))
    }
}
