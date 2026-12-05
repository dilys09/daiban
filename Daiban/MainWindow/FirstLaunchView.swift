import SwiftUI

struct FirstLaunchView: View {
    @ObservedObject var store: TodoStore
    var onFinished: () -> Void

    @State private var title: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        FrostedPanel(cornerRadius: Theme.windowRadius, tint: Theme.cream, tintOpacity: 0.52) {
            VStack(spacing: 22) {
                NuonuoView(size: 88)
                Text(L10n.firstLaunchTitle(store.language))
                    .font(Theme.largeTitleFont)
                    .foregroundStyle(Theme.ink)
                Text(L10n.firstLaunchBody(store.language))
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.inkSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)

                TextField(
                    "",
                    text: $title,
                    prompt: Text(L10n.firstLaunchPrompt(store.language)).foregroundStyle(Theme.inkTertiary)
                )
                .textFieldStyle(.plain)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.ink)
                .tint(Theme.buttonFill)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.86))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Theme.hairlineWarm, lineWidth: 1)
                )
                .focused($focused)
                .onSubmit(submit)
                .frame(maxWidth: 320)

                Button(action: submit) {
                    Text(L10n.firstLaunchButton(store.language))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.buttonText)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 8)
                        .background(
                            Capsule(style: .continuous)
                                .fill(canSubmit ? Theme.buttonFill : Theme.buttonFill.opacity(0.4))
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canSubmit)
            }
            .padding(36)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(2)
        .movableWindow()
        .onAppear { focused = true }
    }

    private var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submit() {
        guard canSubmit else { return }
        store.finishOnboarding(firstTitle: title)
        onFinished()
    }
}
