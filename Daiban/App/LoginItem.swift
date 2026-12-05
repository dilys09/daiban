import Foundation
import ServiceManagement

@available(macOS 13.0, *)
enum ServiceManagementBox {
    static func register() throws {
        try SMAppService.mainApp.register()
    }

    static func unregister() throws {
        try SMAppService.mainApp.unregister()
    }

    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }
}
