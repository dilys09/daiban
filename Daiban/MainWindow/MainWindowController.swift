import AppKit
import SwiftUI

@MainActor
final class MainWindowController: NSObject, NSWindowDelegate {
    private let store: TodoStore
    private let onFinishedOnboarding: () -> Void
    private var window: NSWindow?
    private var highlightID: UUID?

    init(store: TodoStore, onFinishedOnboarding: @escaping () -> Void) {
        self.store = store
        self.onFinishedOnboarding = onFinishedOnboarding
        super.init()
    }

    func showFirstLaunch() {
        present(mode: .onboarding, highlight: nil)
    }

    func showMain(highlight: UUID?) {
        present(mode: .main, highlight: highlight)
    }

    func close() {
        window?.orderOut(nil)
    }

    private enum Mode {
        case onboarding
        case main
    }

    private func present(mode: Mode, highlight: UUID?) {
        highlightID = highlight
        if window == nil {
            window = makeWindow()
        }
        guard let window else { return }
        let root: AnyView
        switch mode {
        case .onboarding:
            root = AnyView(
                FirstLaunchView(store: store) { [weak self] in
                    self?.onFinishedOnboarding()
                    self?.present(mode: .main, highlight: nil)
                }
            )
            window.setContentSize(NSSize(width: 480, height: 360))
            setTrafficLightsVisible(false)
        case .main:
            root = AnyView(
                MainWindowView(
                    store: store,
                    highlightID: highlight,
                    onClose: { [weak self] in self?.close() },
                    onShrinkToOverlay: { [weak self] in self?.close() }
                )
            )
            if window.frame.width < 700 {
                window.setContentSize(NSSize(width: 920, height: 620))
            }
            setTrafficLightsVisible(true)
        }

        let hosting = MovableHostingView(rootView: root)
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = NSColor.clear.cgColor
        window.contentView = hosting
        window.title = L10n.appName(store.language)
        positionIfNeeded(window)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func setTrafficLightsVisible(_ visible: Bool) {
        guard let window else { return }
        window.standardWindowButton(.closeButton)?.isHidden = !visible
        window.standardWindowButton(.miniaturizeButton)?.isHidden = !visible
        window.standardWindowButton(.zoomButton)?.isHidden = true
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 920, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = L10n.appName(store.language)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.isMovableByWindowBackground = true
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.level = .normal
        window.collectionBehavior = [.fullScreenAuxiliary, .moveToActiveSpace]
        window.minSize = NSSize(width: 720, height: 480)
        window.standardWindowButton(.closeButton)?.isHidden = false
        window.standardWindowButton(.miniaturizeButton)?.isHidden = false
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.delegate = self
        window.center()
        return window
    }

    private func positionIfNeeded(_ window: NSWindow) {
        if window.frame.origin == .zero {
            window.center()
        }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }
}
