import Foundation
import Combine
import AppKit

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var items: [TodoItem] = []
    @Published var hasCompletedOnboarding: Bool = false
    @Published var overlayPlacement: OverlayPlacement = .default
    @Published var launchAtLogin: Bool = false
    @Published var language: AppLanguage = .zh

    private let fileURL: URL
    private var saveWork: DispatchWorkItem?

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory())
            let dir = root.appendingPathComponent("Daiban", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            self.fileURL = dir.appendingPathComponent("state.json")
        }
        load()
    }

    var dataFilePath: String { fileURL.path }

    func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            items = []
            hasCompletedOnboarding = false
            overlayPlacement = .default
            launchAtLogin = false
            language = .zh
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let state = try decoder.decode(PersistedState.self, from: data)
            items = state.items
            hasCompletedOnboarding = state.hasCompletedOnboarding
            overlayPlacement = state.overlay
            launchAtLogin = state.launchAtLogin
            language = AppLanguage(rawValue: state.languageCode ?? "zh") ?? .zh
        } catch {
            NSLog("待办：读取本地数据失败，\(error.localizedDescription)")
        }
    }

    func save() {
        let state = PersistedState(
            items: items,
            hasCompletedOnboarding: hasCompletedOnboarding,
            overlay: overlayPlacement,
            launchAtLogin: launchAtLogin,
            languageCode: language.rawValue
        )
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            // Decode must match. Re-save with iso8601 consistently by also using it on load.
            let data = try encoder.encode(state)
            let temp = fileURL.appendingPathExtension("tmp")
            try data.write(to: temp, options: [.atomic])
            if FileManager.default.fileExists(atPath: fileURL.path) {
                _ = try FileManager.default.replaceItemAt(fileURL, withItemAt: temp)
            } else {
                try FileManager.default.moveItem(at: temp, to: fileURL)
            }
        } catch {
            NSLog("待办：保存本地数据失败，\(error.localizedDescription)")
        }
    }

    private func persist() {
        objectWillChange.send()
        save()
    }

    // MARK: - Queries

    func activeItems(in quadrant: Quadrant) -> [TodoItem] {
        items
            .filter { $0.quadrant == quadrant && !$0.isCompleted }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    func item(id: UUID) -> TodoItem? {
        items.first { $0.id == id }
    }

    var incompleteDoNowCount: Int {
        items.filter { $0.quadrant == .doNow && !$0.isCompleted }.count
    }

    /// 最紧要的三件：先「现在就做」，不足再按截止日期补「快点搞定」，再补已设截止日期的「慢慢计划」。「先放放」永不进入。
    func topThree() -> [TodoItem] {
        var result: [TodoItem] = []
        result.append(contentsOf: activeItems(in: .doNow).prefix(3))
        if result.count < 3 {
            let quick = activeItems(in: .doQuick).sorted(by: Self.dueDateAscending)
            result.append(contentsOf: quick.prefix(3 - result.count))
        }
        if result.count < 3 {
            let planned = activeItems(in: .planSlow)
                .filter { $0.dueDate != nil }
                .sorted(by: Self.dueDateAscending)
            result.append(contentsOf: planned.prefix(3 - result.count))
        }
        return result
    }

    private static func dueDateAscending(_ a: TodoItem, _ b: TodoItem) -> Bool {
        switch (a.dueDate, b.dueDate) {
        case let (da?, db?):
            if da != db { return da < db }
            return a.sortOrder < b.sortOrder
        case (_?, nil): return true
        case (nil, _?): return false
        default: return a.sortOrder < b.sortOrder
        }
    }

    // MARK: - Mutations

    @discardableResult
    func add(title: String, in quadrant: Quadrant, notes: String = "", dueDate: Date? = nil) -> TodoItem {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextOrder = (activeItems(in: quadrant).map(\.sortOrder).max() ?? -1) + 1
        let item = TodoItem(title: trimmed, notes: notes, dueDate: dueDate, quadrant: quadrant, sortOrder: nextOrder)
        items.append(item)
        persist()
        return item
    }

    func update(_ item: TodoItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        var next = item
        next.updatedAt = Date()
        items[index] = next
        persist()
    }

    func setTitle(_ id: UUID, _ title: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].title = title
        items[index].updatedAt = Date()
        persist()
    }

    func setNotes(_ id: UUID, _ notes: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].notes = notes
        items[index].updatedAt = Date()
        persist()
    }

    func setDueDate(_ id: UUID, _ date: Date?) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].dueDate = date
        items[index].updatedAt = Date()
        persist()
    }

    func delete(id: UUID) {
        items.removeAll { $0.id == id }
        persist()
    }

    func complete(id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].isCompleted = true
        items[index].completedAt = Date()
        items[index].updatedAt = Date()
        persist()
    }

    /// 将一条放到目标象限的指定位置，并重排该象限（以及来源象限）的 sortOrder。
    func move(id: UUID, to quadrant: Quadrant, at targetIndex: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        let source = items[index].quadrant
        items[index].quadrant = quadrant
        items[index].updatedAt = Date()

        var destination = activeItems(in: quadrant).filter { $0.id != id }
        let clamped = max(0, min(targetIndex, destination.count))
        destination.insert(items[index], at: clamped)
        for (order, item) in destination.enumerated() {
            if let i = items.firstIndex(where: { $0.id == item.id }) {
                items[i].sortOrder = order
            }
        }
        if source != quadrant {
            for (order, item) in activeItems(in: source).enumerated() {
                if let i = items.firstIndex(where: { $0.id == item.id }) {
                    items[i].sortOrder = order
                }
            }
        }
        persist()
    }

    func finishOnboarding(firstTitle: String) {
        _ = add(title: firstTitle, in: .doNow)
        hasCompletedOnboarding = true
        persist()
    }

    func setLanguage(_ language: AppLanguage) {
        guard self.language != language else { return }
        self.language = language
        persist()
        NotificationCenter.default.post(name: .daibanLanguageDidChange, object: language)
    }

    func setOverlayPlacement(_ placement: OverlayPlacement) {
        overlayPlacement = placement
        persist()
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        launchAtLogin = enabled
        persist()
        LoginItemService.setEnabled(enabled)
    }
}

enum LoginItemService {
    static func setEnabled(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppServiceShim.register()
                } else {
                    try SMAppServiceShim.unregister()
                }
            } catch {
                NSLog("待办：设置开机启动失败，\(error.localizedDescription)")
            }
        }
    }

    static func isEnabled() -> Bool {
        if #available(macOS 13.0, *) {
            return SMAppServiceShim.isEnabled
        }
        return false
    }
}

/// 把 ServiceManagement 的调用隔一层，避免在旧系统的编译问题；实际最低版本已是 13。
enum SMAppServiceShim {
    @available(macOS 13.0, *)
    static func register() throws {
        try ServiceManagementBox.register()
    }

    @available(macOS 13.0, *)
    static func unregister() throws {
        try ServiceManagementBox.unregister()
    }

    @available(macOS 13.0, *)
    static var isEnabled: Bool {
        ServiceManagementBox.isEnabled
    }
}
