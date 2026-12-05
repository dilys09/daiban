import AppKit
import SwiftUI

private var retainedDelegate: AppDelegate?

@main
enum DaibanMain {
    static func main() {
        let delegate = AppDelegate()
        retainedDelegate = delegate
        NSApplication.shared.delegate = delegate
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller = AppController.shared
    private var languageObserver: NSObjectProtocol?

    func applicationWillFinishLaunching(_ notification: Notification) {
        buildMainMenu()
        languageObserver = NotificationCenter.default.addObserver(
            forName: .daibanLanguageDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.buildMainMenu()
            }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        controller.start()
        buildMainMenu()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            controller.showMainWindow(highlight: nil)
        }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let languageObserver {
            NotificationCenter.default.removeObserver(languageObserver)
        }
        AppController.shared.store.save()
    }

    @objc func openMainWindow(_ sender: Any?) {
        controller.showMainWindow(highlight: nil)
    }

    @objc func selectLanguageZh(_ sender: Any?) {
        controller.store.setLanguage(.zh)
    }

    @objc func selectLanguageEn(_ sender: Any?) {
        controller.store.setLanguage(.en)
    }

    private func buildMainMenu() {
        let lang = controller.store.language
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L10n.aboutApp(lang), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())

        let languageRoot = NSMenuItem(title: L10n.language(lang), action: nil, keyEquivalent: "")
        let languageMenu = NSMenu()
        let zh = NSMenuItem(title: AppLanguage.zh.menuTitle, action: #selector(selectLanguageZh(_:)), keyEquivalent: "")
        zh.target = self
        zh.state = lang == .zh ? .on : .off
        languageMenu.addItem(zh)
        let en = NSMenuItem(title: AppLanguage.en.menuTitle, action: #selector(selectLanguageEn(_:)), keyEquivalent: "")
        en.target = self
        en.state = lang == .en ? .on : .off
        languageMenu.addItem(en)
        languageRoot.submenu = languageMenu
        appMenu.addItem(languageRoot)

        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L10n.hideApp(lang), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        let hideOthers = NSMenuItem(title: L10n.hideOthers(lang), action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h")
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        appMenu.addItem(hideOthers)
        appMenu.addItem(withTitle: L10n.showAll(lang), action: #selector(NSApplication.unhideAllApplications(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L10n.quitApp(lang), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        mainMenu.addItem(appItem)

        let editItem = NSMenuItem()
        let editMenu = NSMenu(title: L10n.edit(lang))
        editMenu.addItem(withTitle: L10n.undo(lang), action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: L10n.redo(lang), action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: L10n.cut(lang), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: L10n.copy(lang), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: L10n.paste(lang), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: L10n.selectAll(lang), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = editMenu
        mainMenu.addItem(editItem)

        let windowItem = NSMenuItem()
        let windowMenu = NSMenu(title: L10n.window(lang))
        let open = NSMenuItem(title: L10n.openMainWindow(lang), action: #selector(openMainWindow(_:)), keyEquivalent: "o")
        open.target = self
        windowMenu.addItem(open)
        windowMenu.addItem(withTitle: L10n.closeWindow(lang), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        windowMenu.addItem(withTitle: L10n.minimize(lang), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windowItem.submenu = windowMenu
        mainMenu.addItem(windowItem)
        NSApp.windowsMenu = windowMenu

        NSApp.mainMenu = mainMenu
    }
}
