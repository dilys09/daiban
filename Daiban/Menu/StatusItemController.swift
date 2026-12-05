import AppKit
import SwiftUI
import Combine

@MainActor
final class StatusItemController: NSObject {
    private let store: TodoStore
    private let onOpenMain: () -> Void
    private let onQuit: () -> Void
    private var statusItem: NSStatusItem
    private var cancellables: Set<AnyCancellable> = []

    init(store: TodoStore, onOpenMain: @escaping () -> Void, onQuit: @escaping () -> Void) {
        self.store = store
        self.onOpenMain = onOpenMain
        self.onQuit = onQuit
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()
        configure()
        store.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.rebuildMenu() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: .daibanLanguageDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.rebuildMenu() }
            .store(in: &cancellables)
    }

    private func configure() {
        if let button = statusItem.button {
            if let image = NSImage(named: "Logo") {
                let icon = image.copy() as! NSImage
                icon.size = NSSize(width: 18, height: 18)
                button.image = icon
                button.image?.isTemplate = false
            } else {
                button.title = "待"
            }
            button.toolTip = L10n.appName(store.language)
        }
        rebuildMenu()
    }

    private func rebuildMenu() {
        let lang = store.language
        statusItem.button?.toolTip = L10n.appName(lang)

        let menu = NSMenu()
        menu.autoenablesItems = false

        let open = NSMenuItem(title: L10n.openMainWindow(lang), action: #selector(openMain), keyEquivalent: "o")
        open.target = self
        menu.addItem(open)

        menu.addItem(.separator())

        let languageRoot = NSMenuItem(title: L10n.language(lang), action: nil, keyEquivalent: "")
        let languageMenu = NSMenu()
        for option in AppLanguage.allCases {
            let item = NSMenuItem(title: option.menuTitle, action: #selector(selectLanguage(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = option.rawValue
            item.state = store.language == option ? .on : .off
            languageMenu.addItem(item)
        }
        languageRoot.submenu = languageMenu
        menu.addItem(languageRoot)

        let login = NSMenuItem(title: L10n.launchAtLogin(lang), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = store.launchAtLogin ? .on : .off
        menu.addItem(login)

        menu.addItem(.separator())

        let quit = NSMenuItem(title: L10n.quitApp(lang), action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)

        statusItem.menu = menu
    }

    @objc private func openMain() {
        onOpenMain()
    }

    @objc private func toggleLogin() {
        store.setLaunchAtLogin(!store.launchAtLogin)
        rebuildMenu()
    }

    @objc private func selectLanguage(_ sender: NSMenuItem) {
        guard let code = sender.representedObject as? String,
              let language = AppLanguage(rawValue: code) else { return }
        store.setLanguage(language)
        rebuildMenu()
    }

    @objc private func quit() {
        onQuit()
    }
}
