import AppKit
import SwiftUI
import Combine

@MainActor
final class AppController: ObservableObject {
    static let shared = AppController()

    let store = TodoStore()
    private(set) var overlay: OverlayController!
    private(set) var mainWindow: MainWindowController!
    private(set) var statusItem: StatusItemController!

    private init() {}

    func start() {
        if store.launchAtLogin != LoginItemService.isEnabled() {
            // 以本机偏好为准，尝试同步系统登录项状态。
            LoginItemService.setEnabled(store.launchAtLogin)
        }

        overlay = OverlayController(
            store: store,
            onOpenMain: { [weak self] itemID in
                self?.showMainWindow(highlight: itemID)
            }
        )
        mainWindow = MainWindowController(
            store: store,
            onFinishedOnboarding: { [weak self] in
                self?.overlay.show()
            }
        )
        statusItem = StatusItemController(
            store: store,
            onOpenMain: { [weak self] in self?.showMainWindow(highlight: nil) },
            onQuit: { NSApp.terminate(nil) }
        )

        if store.hasCompletedOnboarding {
            overlay.show()
        } else {
            mainWindow.showFirstLaunch()
        }
    }

    func showMainWindow(highlight itemID: UUID?) {
        if !store.hasCompletedOnboarding {
            mainWindow.showFirstLaunch()
            return
        }
        mainWindow.showMain(highlight: itemID)
        NSApp.activate(ignoringOtherApps: true)
    }
}
