import SwiftUI
import AppKit

typealias AppState<Value> = SwiftUI.State<Value>

enum Theme {
    /// 乳酪暖底
    static let cream = Color(red: 0.980, green: 0.955, blue: 0.925)
    static let creamDeep = Color(red: 0.965, green: 0.935, blue: 0.900)
    /// 主文字，暖褐
    static let ink = Color(red: 0.259, green: 0.196, blue: 0.165)
    static let inkSecondary = Color(red: 0.42, green: 0.35, blue: 0.31)
    static let inkTertiary = Color(red: 0.55, green: 0.48, blue: 0.43)
    /// 细线
    static let hairline = Color.white.opacity(0.62)
    static let hairlineWarm = Color(red: 0.78, green: 0.70, blue: 0.62).opacity(0.7)
    /// 按钮暖褐
    static let buttonFill = Color(red: 0.545, green: 0.400, blue: 0.333)
    static let buttonText = Color(red: 0.99, green: 0.97, blue: 0.95)
    /// 删除 / 过期
    static let rose = Color(red: 0.72, green: 0.38, blue: 0.36)
    static let roseSoft = Color(red: 0.75, green: 0.45, blue: 0.42)

    static let leaf = Color(red: 0.55, green: 0.64, blue: 0.45)
    static let blush = Color(red: 0.96, green: 0.78, blue: 0.74)

    /// 四象限点缀色（用于细边 / 色条，不当整块底）
    static let planBlue = Color(red: 0.72, green: 0.82, blue: 0.90)
    static let doNowPeach = Color(red: 0.92, green: 0.78, blue: 0.72)
    static let putAsideMauve = Color(red: 0.82, green: 0.76, blue: 0.84)
    static let doQuickCream = Color(red: 0.90, green: 0.84, blue: 0.68)

    static let windowRadius: CGFloat = 24
    static let tileRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20
    static let rowRadius: CGFloat = 12
    static let iconSize: CGFloat = 52
    static let hoverCardWidth: CGFloat = 228

    static var titleFont: Font { .system(size: 22, weight: .semibold, design: .rounded) }
    static var sectionFont: Font { .system(size: 13, weight: .semibold, design: .rounded) }
    static var bodyFont: Font { .system(size: 13, weight: .regular, design: .rounded) }
    static var captionFont: Font { .system(size: 11, weight: .medium, design: .rounded) }
    static var largeTitleFont: Font { .system(size: 28, weight: .semibold, design: .rounded) }
}

/// 浅色磨砂：强制浅色外观，避免系统把输入框文字设成白色。
final class DraggableVisualEffectView: NSVisualEffectView {
    override var mouseDownCanMoveWindow: Bool { true }
}

final class MovableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}

struct FrostedBackdrop: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .underWindowBackground
    var blending: NSVisualEffectView.BlendingMode = .behindWindow

    func makeNSView(context: Context) -> DraggableVisualEffectView {
        let view = DraggableVisualEffectView()
        configure(view)
        return view
    }

    func updateNSView(_ view: DraggableVisualEffectView, context: Context) {
        configure(view)
    }

    private func configure(_ view: DraggableVisualEffectView) {
        view.material = material
        view.blendingMode = blending
        view.state = .active
        view.isEmphasized = true
        view.appearance = NSAppearance(named: .vibrantLight)
        view.wantsLayer = true
    }
}

extension View {
    /// 在空白处按住可拖动窗口（macOS 15+）。
    @ViewBuilder
    func movableWindow() -> some View {
        if #available(macOS 15.0, *) {
            self.gesture(WindowDragGesture())
        } else {
            self
        }
    }
}

struct FrostedPanel<Content: View>: View {
    var cornerRadius: CGFloat = Theme.windowRadius
    var tint: Color = Theme.cream
    var tintOpacity: Double = 0.36
    var content: Content

    init(
        cornerRadius: CGFloat = Theme.windowRadius,
        tint: Color = Theme.cream,
        tintOpacity: Double = 0.52,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.tint = tint
        self.tintOpacity = tintOpacity
        self.content = content()
    }

    var body: some View {
        content
            .background(
                ZStack {
                    FrostedBackdrop(material: .underWindowBackground, blending: .behindWindow)
                    tint.opacity(tintOpacity)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Theme.hairlineWarm, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.10), radius: 22, x: 0, y: 10)
    }
}

enum DateLabel {
    static func short(_ date: Date?, language: AppLanguage = .zh, now: Date = Date()) -> String? {
        guard let date else { return nil }
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return L10n.today(language) }
        if calendar.isDateInTomorrow(date) { return L10n.tomorrow(language) }
        if calendar.isDateInYesterday(date) { return L10n.yesterday(language) }
        let formatter = DateFormatter()
        formatter.locale = language.locale
        formatter.dateFormat = language == .zh ? "M/d" : "MMM d"
        return formatter.string(from: date)
    }

    static func long(_ date: Date, language: AppLanguage = .zh) -> String {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        formatter.dateFormat = language == .zh ? "M月d日 EEEE" : "EEEE, MMM d"
        return formatter.string(from: date)
    }

    static func isOverdue(_ date: Date?, now: Date = Date()) -> Bool {
        guard let date else { return false }
        return date < Calendar.current.startOfDay(for: now)
    }
}
