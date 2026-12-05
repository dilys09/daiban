import Foundation

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case zh
    case en

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .zh: return "中"
        case .en: return "EN"
        }
    }

    var menuTitle: String {
        switch self {
        case .zh: return "中文"
        case .en: return "English"
        }
    }

    var locale: Locale {
        switch self {
        case .zh: return Locale(identifier: "zh_CN")
        case .en: return Locale(identifier: "en_US")
        }
    }
}

enum L10n {
    static func appName(_ lang: AppLanguage) -> String {
        switch lang {
        case .zh: return "待办"
        case .en: return "Todo"
        }
    }

    static func quadrant(_ q: Quadrant, _ lang: AppLanguage) -> String {
        switch (q, lang) {
        case (.doNow, .zh): return "现在就做"
        case (.doNow, .en): return "Do now"
        case (.planSlow, .zh): return "慢慢计划"
        case (.planSlow, .en): return "Schedule"
        case (.doQuick, .zh): return "快点搞定"
        case (.doQuick, .en): return "Delegate"
        case (.putAside, .zh): return "先放放"
        case (.putAside, .en): return "Later"
        }
    }

    static func quadrantHint(_ q: Quadrant, _ lang: AppLanguage) -> String {
        switch (q, lang) {
        case (.doNow, .zh): return "重要且紧急"
        case (.doNow, .en): return "Important & urgent"
        case (.planSlow, .zh): return "重要但不紧急"
        case (.planSlow, .en): return "Important, not urgent"
        case (.doQuick, .zh): return "不重要但紧急"
        case (.doQuick, .en): return "Urgent, not important"
        case (.putAside, .zh): return "不重要也不紧急"
        case (.putAside, .en): return "Neither important nor urgent"
        }
    }

    static func emptyQuadrant(_ lang: AppLanguage) -> String {
        lang == .zh ? "还没有事" : "Nothing here"
    }

    static func addPrompt(_ lang: AppLanguage) -> String {
        lang == .zh ? "写一件事，回车添加" : "Write a task, press Return"
    }

    static func unifiedAdd(_ lang: AppLanguage) -> String {
        lang == .zh ? "添加待办" : "Add todo"
    }

    static func chooseQuadrant(_ lang: AppLanguage) -> String {
        lang == .zh ? "放到哪个象限" : "Choose a quadrant"
    }

    static func importantQuestion(_ lang: AppLanguage) -> String {
        lang == .zh ? "重要吗？" : "Important?"
    }

    static func urgentQuestion(_ lang: AppLanguage) -> String {
        lang == .zh ? "紧急吗？" : "Urgent?"
    }

    static func yes(_ lang: AppLanguage) -> String {
        lang == .zh ? "是" : "Yes"
    }

    static func no(_ lang: AppLanguage) -> String {
        lang == .zh ? "否" : "No"
    }

    static func willGoTo(_ lang: AppLanguage, _ quadrant: Quadrant) -> String {
        let name = quadrant.localizedTitle(lang)
        return lang == .zh ? "将放到「\(name)」" : "Goes to \(name)"
    }

    static func addHere(_ lang: AppLanguage) -> String {
        lang == .zh ? "点这里添加" : "Click to add"
    }

    static func focusAddBar(_ lang: AppLanguage) -> String {
        lang == .zh ? "聚焦添加栏" : "Focus add bar"
    }

    static func cancel(_ lang: AppLanguage) -> String {
        lang == .zh ? "取消" : "Cancel"
    }

    static func topThreeTitle(_ lang: AppLanguage) -> String {
        lang == .zh ? "最紧要的三件" : "Top three"
    }

    static func allDone(_ lang: AppLanguage) -> String {
        lang == .zh ? "都做完啦" : "All clear"
    }

    static func openDetails(_ lang: AppLanguage) -> String {
        lang == .zh ? "打开详情" : "Open details"
    }

    static func shrinkToOverlay(_ lang: AppLanguage) -> String {
        lang == .zh ? "缩小到浮层" : "Back to overlay"
    }

    static func minimize(_ lang: AppLanguage) -> String {
        lang == .zh ? "最小化" : "Minimize"
    }

    static func close(_ lang: AppLanguage) -> String {
        lang == .zh ? "关闭" : "Close"
    }

    static func language(_ lang: AppLanguage) -> String {
        lang == .zh ? "语言" : "Language"
    }

    static func detailTitle(_ lang: AppLanguage) -> String {
        lang == .zh ? "待办详情" : "Todo detail"
    }

    static func titlePlaceholder(_ lang: AppLanguage) -> String {
        lang == .zh ? "标题" : "Title"
    }

    static func dueDate(_ lang: AppLanguage) -> String {
        lang == .zh ? "截止日期" : "Due date"
    }

    static func addDate(_ lang: AppLanguage) -> String {
        lang == .zh ? "添加日期" : "Add date"
    }

    static func clear(_ lang: AppLanguage) -> String {
        lang == .zh ? "清除" : "Clear"
    }

    static func notes(_ lang: AppLanguage) -> String {
        lang == .zh ? "备注" : "Notes"
    }

    static func deleteItem(_ lang: AppLanguage) -> String {
        lang == .zh ? "删除这一条" : "Delete"
    }

    static func confirmDelete(_ lang: AppLanguage) -> String {
        lang == .zh ? "真的删除？" : "Delete for real?"
    }

    static func save(_ lang: AppLanguage) -> String {
        lang == .zh ? "保存" : "Save"
    }

    static func saveHelp(_ lang: AppLanguage) -> String {
        lang == .zh ? "关掉详情，不会把这件事勾成完成" : "Close detail without completing"
    }

    static func complete(_ lang: AppLanguage) -> String {
        lang == .zh ? "完成" : "Complete"
    }

    static func firstLaunchTitle(_ lang: AppLanguage) -> String {
        lang == .zh ? "先写一件最想做的事" : "Start with one thing that matters"
    }

    static func firstLaunchBody(_ lang: AppLanguage) -> String {
        switch lang {
        case .zh:
            return "写完后先放进「现在就做」，以后每天打开只会在桌面边缘看到一枚小图标。"
        case .en:
            return "It goes into Do now. Later launches show only a small edge icon."
        }
    }

    static func firstLaunchPrompt(_ lang: AppLanguage) -> String {
        lang == .zh ? "例如：交周报" : "e.g. Send the weekly update"
    }

    static func firstLaunchButton(_ lang: AppLanguage) -> String {
        lang == .zh ? "先放进「现在就做」" : "Put in Do now"
    }

    static func openMainWindow(_ lang: AppLanguage) -> String {
        lang == .zh ? "打开主窗口" : "Open main window"
    }

    static func launchAtLogin(_ lang: AppLanguage) -> String {
        lang == .zh ? "开机启动" : "Open at Login"
    }

    static func quitApp(_ lang: AppLanguage) -> String {
        lang == .zh ? "退出待办" : "Quit Todo"
    }

    static func aboutApp(_ lang: AppLanguage) -> String {
        lang == .zh ? "关于待办" : "About Todo"
    }

    static func hideApp(_ lang: AppLanguage) -> String {
        lang == .zh ? "隐藏待办" : "Hide Todo"
    }

    static func hideOthers(_ lang: AppLanguage) -> String {
        lang == .zh ? "隐藏其他" : "Hide Others"
    }

    static func showAll(_ lang: AppLanguage) -> String {
        lang == .zh ? "显示全部" : "Show All"
    }

    static func edit(_ lang: AppLanguage) -> String {
        lang == .zh ? "编辑" : "Edit"
    }

    static func undo(_ lang: AppLanguage) -> String {
        lang == .zh ? "撤销" : "Undo"
    }

    static func redo(_ lang: AppLanguage) -> String {
        lang == .zh ? "重做" : "Redo"
    }

    static func cut(_ lang: AppLanguage) -> String {
        lang == .zh ? "剪切" : "Cut"
    }

    static func copy(_ lang: AppLanguage) -> String {
        lang == .zh ? "拷贝" : "Copy"
    }

    static func paste(_ lang: AppLanguage) -> String {
        lang == .zh ? "粘贴" : "Paste"
    }

    static func selectAll(_ lang: AppLanguage) -> String {
        lang == .zh ? "全选" : "Select All"
    }

    static func window(_ lang: AppLanguage) -> String {
        lang == .zh ? "窗口" : "Window"
    }

    static func closeWindow(_ lang: AppLanguage) -> String {
        lang == .zh ? "关闭窗口" : "Close Window"
    }

    static func today(_ lang: AppLanguage) -> String {
        lang == .zh ? "今天" : "Today"
    }

    static func tomorrow(_ lang: AppLanguage) -> String {
        lang == .zh ? "明天" : "Tomorrow"
    }

    static func yesterday(_ lang: AppLanguage) -> String {
        lang == .zh ? "昨天" : "Yesterday"
    }
}

extension Notification.Name {
    static let daibanLanguageDidChange = Notification.Name("daibanLanguageDidChange")
}
