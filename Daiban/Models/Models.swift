import Foundation
import SwiftUI

enum Quadrant: String, Codable, CaseIterable, Identifiable, Hashable {
    case doNow = "现在就做"
    case planSlow = "慢慢计划"
    case doQuick = "快点搞定"
    case putAside = "先放放"

    var id: String { rawValue }

    /// Keep Chinese raw values for Codable compatibility with existing state.json.
    var title: String { rawValue }

    func localizedTitle(_ language: AppLanguage) -> String {
        L10n.quadrant(self, language)
    }

    /// Matrix: top-left important+urgent, top-right important, bottom-left urgent, bottom-right neither.
    var gridIndex: Int {
        switch self {
        case .doNow: return 0
        case .planSlow: return 1
        case .doQuick: return 2
        case .putAside: return 3
        }
    }

    var tint: Color {
        switch self {
        case .planSlow: return Theme.planBlue
        case .doNow: return Theme.doNowPeach
        case .putAside: return Theme.putAsideMauve
        case .doQuick: return Theme.doQuickCream
        }
    }

    func accessibilityHint(_ language: AppLanguage) -> String {
        L10n.quadrantHint(self, language)
    }

    /// Eisenhower mapping: important+urgent → doNow, important → planSlow, urgent → doQuick, else putAside.
    static func from(important: Bool, urgent: Bool) -> Quadrant {
        switch (important, urgent) {
        case (true, true): return .doNow
        case (true, false): return .planSlow
        case (false, true): return .doQuick
        case (false, false): return .putAside
        }
    }
}

enum ScreenEdge: String, Codable, CaseIterable {
    case left, right, top, bottom
}

struct TodoItem: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var quadrant: Quadrant
    var sortOrder: Int
    var isCompleted: Bool
    var completedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        quadrant: Quadrant,
        sortOrder: Int,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.quadrant = quadrant
        self.sortOrder = sortOrder
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var hasNotes: Bool { !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}

struct OverlayPlacement: Codable, Equatable {
    var edge: ScreenEdge
    /// Offset along the edge. Left/right: y from bottom; top/bottom: x from left.
    var offset: CGFloat

    static let `default` = OverlayPlacement(edge: .right, offset: -1)
}

struct PersistedState: Codable {
    var items: [TodoItem]
    var hasCompletedOnboarding: Bool
    var overlay: OverlayPlacement
    var launchAtLogin: Bool
    var languageCode: String?

    static let empty = PersistedState(
        items: [],
        hasCompletedOnboarding: false,
        overlay: .default,
        launchAtLogin: false,
        languageCode: AppLanguage.zh.rawValue
    )
}
