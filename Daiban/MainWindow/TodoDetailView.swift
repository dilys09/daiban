import SwiftUI

struct TodoDetailView: View {
    @ObservedObject var store: TodoStore
    let itemID: UUID
    var onClose: () -> Void

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var dueDate: Date = Date()
    @State private var hasDueDate = false
    @State private var confirmDelete = false

    private var item: TodoItem? { store.item(id: itemID) }

    var body: some View {
        ZStack {
            Color.black.opacity(0.10)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)

            FrostedPanel(cornerRadius: Theme.cardRadius, tint: Theme.cream, tintOpacity: 0.28) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 10) {
                        NuonuoView(size: 44)
                        Text(L10n.detailTitle(store.language))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.inkSecondary)
                        Spacer()
                        CloseGlyphButton(helpText: L10n.close(store.language), action: onClose)
                    }

                    TextField(L10n.titlePlaceholder(store.language), text: $title, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(Theme.largeTitleFont)
                        .foregroundStyle(Theme.ink)
                        .onChange(of: title) { _, newValue in
                            store.setTitle(itemID, newValue)
                        }

                    HStack(spacing: 10) {
                        Text(L10n.dueDate(store.language))
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.inkTertiary)
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.inkTertiary)
                        if hasDueDate {
                            DatePicker("", selection: $dueDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .environment(\.locale, store.language.locale)
                                .onChange(of: dueDate) { _, newValue in
                                    store.setDueDate(itemID, Calendar.current.startOfDay(for: newValue))
                                }
                            Button(L10n.clear(store.language)) {
                                hasDueDate = false
                                store.setDueDate(itemID, nil)
                            }
                            .buttonStyle(.plain)
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.inkSecondary)
                        } else {
                            Button(L10n.addDate(store.language)) {
                                hasDueDate = true
                                let today = Calendar.current.startOfDay(for: Date())
                                dueDate = today
                                store.setDueDate(itemID, today)
                            }
                            .buttonStyle(.plain)
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.inkSecondary)
                        }
                        Spacer()
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.notes(store.language))
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.inkTertiary)
                        TextEditor(text: $notes)
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.ink)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 72)
                            .onChange(of: notes) { _, newValue in
                                store.setNotes(itemID, newValue)
                            }
                    }

                    HStack {
                        Button {
                            if confirmDelete {
                                store.delete(id: itemID)
                                onClose()
                            } else {
                                confirmDelete = true
                            }
                        } label: {
                            Text(confirmDelete ? L10n.confirmDelete(store.language) : L10n.deleteItem(store.language))
                                .font(Theme.bodyFont)
                                .foregroundStyle(Theme.rose)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Button(action: onClose) {
                            Text(L10n.save(store.language))
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.buttonText)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(Theme.buttonFill)
                                )
                        }
                        .buttonStyle(.plain)
                        .help(L10n.saveHelp(store.language))
                    }
                }
                .padding(24)
                .frame(width: 420)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear(perform: load)
        .onExitCommand(perform: onClose)
    }

    private func load() {
        guard let item else { return }
        title = item.title
        notes = item.notes
        if let due = item.dueDate {
            hasDueDate = true
            dueDate = due
        }
    }
}

struct QuadrantWash: View {
    var language: AppLanguage

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                wash(L10n.quadrant(.doNow, language), Theme.doNowPeach)
                wash(L10n.quadrant(.planSlow, language), Theme.planBlue)
            }
            HStack(spacing: 0) {
                wash(L10n.quadrant(.doQuick, language), Theme.doQuickCream)
                wash(L10n.quadrant(.putAside, language), Theme.putAsideMauve)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Theme.windowRadius, style: .continuous))
    }

    private func wash(_ title: String, _ color: Color) -> some View {
        ZStack(alignment: .leading) {
            Theme.cream.opacity(0.55)
            color.opacity(0.18)
            Text(title)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(Theme.ink.opacity(0.22))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CloseGlyphButton: View {
    var helpText: String = "Close"
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.inkSecondary)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(helpText)
    }
}
