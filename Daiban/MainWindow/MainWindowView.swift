import SwiftUI
import AppKit

struct MainWindowView: View {
    @ObservedObject var store: TodoStore
    var highlightID: UUID?
    var onClose: () -> Void
    var onShrinkToOverlay: () -> Void

    @State private var detailID: UUID?
    @State private var activeHighlight: UUID?
    @State private var isAdding = false
    @State private var draft = ""
    @State private var isImportant = true
    @State private var isUrgent = true
    @FocusState private var addFocused: Bool

    private var targetQuadrant: Quadrant {
        Quadrant.from(important: isImportant, urgent: isUrgent)
    }

    var body: some View {
        FrostedPanel(cornerRadius: Theme.windowRadius, tint: Theme.cream, tintOpacity: 0.34) {
            VStack(spacing: 14) {
                header
                quadrantGrid
            }
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
        .padding(2)
        .overlay {
            if isAdding {
                AddTodoSheet(
                    store: store,
                    draft: $draft,
                    isImportant: $isImportant,
                    isUrgent: $isUrgent,
                    addFocused: $addFocused,
                    targetQuadrant: targetQuadrant,
                    onCommit: commitAdd,
                    onDismiss: dismissAdd
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else if let detailID {
                TodoDetailView(store: store, itemID: detailID, onClose: { self.detailID = nil })
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: isAdding)
        .animation(.easeInOut(duration: 0.18), value: detailID)
        .onAppear { applyHighlight(highlightID) }
        .onChange(of: highlightID) { _, newValue in applyHighlight(newValue) }
        .onExitCommand {
            if isAdding {
                dismissAdd()
            } else if detailID != nil {
                detailID = nil
            } else {
                onClose()
            }
        }
        .background(
            Button("") { openAdd() }
                .keyboardShortcut("n", modifiers: [.command])
                .opacity(0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        )
    }

    private var header: some View {
        HStack(spacing: 10) {
            Color.clear.frame(width: 64, height: 1)
            NuonuoView(size: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(L10n.appName(store.language))
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.ink)
                Text(DateLabel.long(Date(), language: store.language))
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.inkTertiary)
            }
            Spacer(minLength: 8)
            HeaderIconButton(
                systemName: "plus",
                help: L10n.unifiedAdd(store.language),
                action: { openAdd() }
            )
            HeaderIconButton(
                systemName: "arrow.down.right.and.arrow.up.left",
                help: L10n.shrinkToOverlay(store.language),
                action: onShrinkToOverlay
            )
        }
        .contentShape(Rectangle())
        .movableWindow()
    }

    private var quadrantGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                QuadrantView(
                    store: store,
                    quadrant: .doNow,
                    highlightID: activeHighlight,
                    onOpen: open,
                    onRequestAdd: { openAdd(for: .doNow) }
                )
                QuadrantView(
                    store: store,
                    quadrant: .planSlow,
                    highlightID: activeHighlight,
                    onOpen: open,
                    onRequestAdd: { openAdd(for: .planSlow) }
                )
            }
            HStack(spacing: 12) {
                QuadrantView(
                    store: store,
                    quadrant: .doQuick,
                    highlightID: activeHighlight,
                    onOpen: open,
                    onRequestAdd: { openAdd(for: .doQuick) }
                )
                QuadrantView(
                    store: store,
                    quadrant: .putAside,
                    highlightID: activeHighlight,
                    onOpen: open,
                    onRequestAdd: { openAdd(for: .putAside) }
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func applyHighlight(_ id: UUID?) {
        activeHighlight = id
        if let id {
            detailID = id
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                if activeHighlight == id {
                    activeHighlight = nil
                }
            }
        }
    }

    private func open(_ id: UUID) {
        isAdding = false
        detailID = id
    }

    private func openAdd(for quadrant: Quadrant? = nil) {
        detailID = nil
        if let quadrant {
            switch quadrant {
            case .doNow: isImportant = true; isUrgent = true
            case .planSlow: isImportant = true; isUrgent = false
            case .doQuick: isImportant = false; isUrgent = true
            case .putAside: isImportant = false; isUrgent = false
            }
        } else {
            isImportant = true
            isUrgent = true
        }
        draft = ""
        isAdding = true
        DispatchQueue.main.async { addFocused = true }
    }

    private func dismissAdd() {
        isAdding = false
        draft = ""
        addFocused = false
    }

    private func commitAdd() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let created = store.add(title: trimmed, in: targetQuadrant)
        dismissAdd()
        detailID = created.id
    }
}

struct AddTodoSheet: View {
    @ObservedObject var store: TodoStore
    @Binding var draft: String
    @Binding var isImportant: Bool
    @Binding var isUrgent: Bool
    var addFocused: FocusState<Bool>.Binding
    var targetQuadrant: Quadrant
    var onCommit: () -> Void
    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.12)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)

            FrostedPanel(cornerRadius: Theme.cardRadius, tint: Theme.cream, tintOpacity: 0.28) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        NuonuoView(size: 36)
                        Text(L10n.unifiedAdd(store.language))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                        CloseGlyphButton(helpText: L10n.close(store.language), action: onDismiss)
                    }

                    TextField(
                        "",
                        text: $draft,
                        prompt: Text(L10n.addPrompt(store.language)).foregroundStyle(Theme.inkTertiary),
                        axis: .vertical
                    )
                    .textFieldStyle(.plain)
                    .font(Theme.largeTitleFont)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.buttonFill)
                    .focused(addFocused)
                    .onSubmit(onCommit)

                    VStack(alignment: .leading, spacing: 10) {
                        binaryChip(title: L10n.importantQuestion(store.language), isOn: $isImportant)
                        binaryChip(title: L10n.urgentQuestion(store.language), isOn: $isUrgent)
                    }

                    HStack {
                        Text(L10n.willGoTo(store.language, targetQuadrant))
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.inkTertiary)
                        Spacer()
                        Button(action: onCommit) {
                            Text(L10n.unifiedAdd(store.language))
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.buttonText)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(canCommit ? Theme.buttonFill : Theme.buttonFill.opacity(0.35))
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canCommit)
                    }
                }
                .padding(22)
                .frame(width: 420)
            }
            .shadow(color: Color.black.opacity(0.12), radius: 28, y: 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { addFocused.wrappedValue = true }
        .onExitCommand(perform: onDismiss)
    }

    private var canCommit: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func binaryChip(title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(Theme.captionFont)
                .foregroundStyle(Theme.inkSecondary)
                .frame(width: 72, alignment: .leading)
            chipButton(L10n.yes(store.language), selected: isOn.wrappedValue) {
                isOn.wrappedValue = true
            }
            chipButton(L10n.no(store.language), selected: !isOn.wrappedValue) {
                isOn.wrappedValue = false
            }
            Spacer(minLength: 0)
        }
    }

    private func chipButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(selected ? Theme.buttonText : Theme.inkSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule(style: .continuous)
                        .fill(selected ? Theme.buttonFill.opacity(0.92) : Color.white.opacity(0.42))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(selected ? Color.clear : Theme.hairlineWarm, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct HeaderIconButton: View {
    var systemName: String
    var help: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.inkSecondary)
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.42))
                )
                .overlay(
                    Circle()
                        .strokeBorder(Theme.hairlineWarm, lineWidth: 1)
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}
