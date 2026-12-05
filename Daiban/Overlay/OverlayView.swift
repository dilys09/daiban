import SwiftUI
import AppKit

struct OverlayRootView: View {
    @ObservedObject var controller: OverlayController
    @ObservedObject private var store: TodoStore

    init(controller: OverlayController) {
        self.controller = controller
        self.store = controller.store
    }

    var body: some View {
        let edge = resolvedEdge
        let stackAxis: Axis.Set = (edge == .top || edge == .bottom) ? .vertical : .horizontal

        Group {
            if stackAxis == .horizontal {
                HStack(spacing: 8) {
                    if edge == .right { card; icon }
                    else { icon; card }
                }
            } else {
                VStack(spacing: 8) {
                    if edge == .top { card; icon }
                    else { icon; card }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment(for: edge))
        .padding(0)
        .onHover { hovering in
            if hovering { controller.hoverEntered() }
            else { controller.hoverExited() }
        }
    }

    private var resolvedEdge: ScreenEdge {
        store.overlayPlacement.edge
    }

    private func alignment(for edge: ScreenEdge) -> Alignment {
        switch edge {
        case .right: return .trailing
        case .left: return .leading
        case .top: return .top
        case .bottom: return .bottom
        }
    }

    private var icon: some View {
        OverlayIconView(
            badge: store.incompleteDoNowCount,
            onDragChanged: { point in
                if !controller.isDragging { controller.beginDrag() }
                controller.drag(to: point)
            },
            onDragEnded: {
                controller.endDrag()
            },
            onClick: {
                controller.openMain(itemID: nil)
            }
        )
        .frame(width: Theme.iconSize, height: Theme.iconSize)
    }

    @ViewBuilder
    private var card: some View {
        if controller.isExpanded && !controller.isDragging {
            OverlayHoverCard(
                items: store.topThree(),
                language: store.language,
                onSelect: { id in controller.openMain(itemID: id) },
                onOpenDetails: { controller.openMain(itemID: nil) }
            )
            .transition(.opacity.combined(with: .move(edge: transitionEdge)))
        }
    }

    private var transitionEdge: Edge {
        switch resolvedEdge {
        case .right: return .trailing
        case .left: return .leading
        case .top: return .top
        case .bottom: return .bottom
        }
    }
}

struct OverlayIconView: View {
    var badge: Int
    var onDragChanged: (NSPoint) -> Void
    var onDragEnded: () -> Void
    var onClick: () -> Void

    @State private var dragging = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Image("Logo")
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: Theme.iconSize, height: Theme.iconSize)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 2)

            if badge > 0 {
                Text(badge > 99 ? "99+" : "\(badge)")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, badge > 9 ? 4 : 0)
                    .frame(minWidth: 16, minHeight: 16)
                    .background(Circle().fill(Color(red: 0.95, green: 0.62, blue: 0.52)))
                    .offset(x: -3, y: -3)
            }
        }
        .frame(width: Theme.iconSize, height: Theme.iconSize)
        .contentShape(Rectangle())
        .gesture(dragGesture)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                let translation = hypot(value.translation.width, value.translation.height)
                if !dragging && translation > 6 {
                    dragging = true
                }
                if dragging {
                    onDragChanged(NSEvent.mouseLocation)
                }
            }
            .onEnded { _ in
                let wasDragging = dragging
                dragging = false
                if wasDragging {
                    onDragEnded()
                } else {
                    onClick()
                }
            }
    }
}

struct OverlayHoverCard: View {
    var items: [TodoItem]
    var language: AppLanguage
    var onSelect: (UUID) -> Void
    var onOpenDetails: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                NuonuoView(size: 18)
                Text(L10n.topThreeTitle(language))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.inkSecondary)
                Spacer(minLength: 0)
            }

            if items.isEmpty {
                Text(L10n.allDone(language))
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.inkTertiary)
                    .padding(.vertical, 8)
            } else {
                ForEach(items) { item in
                    Button {
                        onSelect(item.id)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(item.title)
                                .font(Theme.bodyFont)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            if let label = DateLabel.short(item.dueDate, language: language) {
                                Text(label)
                                    .font(Theme.captionFont)
                                    .foregroundStyle(DateLabel.isOverdue(item.dueDate) ? Theme.roseSoft : Theme.inkTertiary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help(L10n.openDetails(language))
                }
            }

            Divider().opacity(0.35)

            Button(action: onOpenDetails) {
                HStack(spacing: 4) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                    Text(L10n.openDetails(language))
                        .font(.system(size: 11, weight: .semibold))
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Theme.inkSecondary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(width: Theme.hoverCardWidth, alignment: .leading)
        .background(
            ZStack {
                FrostedBackdrop(material: .underWindowBackground, blending: .behindWindow)
                Theme.cream.opacity(0.42)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Theme.hairlineWarm, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
    }
}
