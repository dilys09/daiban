import AppKit
import SwiftUI
import QuartzCore

@MainActor
final class OverlayController: NSObject, ObservableObject {
    @Published var isExpanded = false
    @Published private(set) var isDragging = false

    let store: TodoStore
    let onOpenMain: (UUID?) -> Void

    private var panel: NSPanel!
    private var hosting: NSHostingView<OverlayRootView>!
    private var collapseWork: DispatchWorkItem?
    private var expandWork: DispatchWorkItem?

    private let iconSize = Theme.iconSize
    private let cardWidth = Theme.hoverCardWidth
    private let cardHeight: CGFloat = 196
    private let gap: CGFloat = 8

    init(store: TodoStore, onOpenMain: @escaping (UUID?) -> Void) {
        self.store = store
        self.onOpenMain = onOpenMain
        super.init()
        setupPanel()
        // OverlayRootView 已观察 store 与 controller，不必在每次变更时重建根视图。
    }

    func show() {
        layout(animated: false)
        panel.orderFrontRegardless()
    }

    func hide() {
        panel.orderOut(nil)
        isExpanded = false
    }

    // MARK: - Hover / click

    func hoverEntered() {
        collapseWork?.cancel()
        guard !isDragging else { return }
        expandWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.isDragging else { return }
            self.setExpanded(true)
        }
        expandWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08, execute: work)
    }

    func hoverExited() {
        expandWork?.cancel()
        collapseWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.setExpanded(false)
        }
        collapseWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20, execute: work)
    }

    func openMain(itemID: UUID?) {
        collapseWork?.cancel()
        setExpanded(false)
        onOpenMain(itemID)
    }

    // MARK: - Drag and snap

    func beginDrag() {
        isDragging = true
        collapseWork?.cancel()
        expandWork?.cancel()
        setExpanded(false)
    }

    func drag(to screenPoint: NSPoint) {
        guard isDragging, let panel else { return }
        let size = CGSize(width: iconSize, height: iconSize)
        // screenPoint 是鼠标位置，图标中心跟随鼠标。
        var frame = NSRect(
            x: screenPoint.x - size.width / 2,
            y: screenPoint.y - size.height / 2,
            width: size.width,
            height: size.height
        )
        if let screen = screenContaining(screenPoint) {
            let vis = screen.visibleFrame
            frame.origin.x = min(max(frame.origin.x, vis.minX), vis.maxX - size.width)
            frame.origin.y = min(max(frame.origin.y, vis.minY), vis.maxY - size.height)
        }
        panel.setFrame(frame, display: true)
    }

    func endDrag() {
        defer { isDragging = false }
        guard let panel else { return }
        let center = NSPoint(x: panel.frame.midX, y: panel.frame.midY)
        let screen = screenContaining(center) ?? NSScreen.main ?? NSScreen.screens[0]
        let vis = screen.visibleFrame
        let distances: [(ScreenEdge, CGFloat)] = [
            (.left, abs(center.x - vis.minX)),
            (.right, abs(vis.maxX - center.x)),
            (.bottom, abs(center.y - vis.minY)),
            (.top, abs(vis.maxY - center.y))
        ]
        let edge = distances.min(by: { $0.1 < $1.1 })?.0 ?? .right
        let offset: CGFloat
        switch edge {
        case .left, .right:
            offset = panel.frame.minY
        case .top, .bottom:
            offset = panel.frame.minX
        }
        store.setOverlayPlacement(OverlayPlacement(edge: edge, offset: offset))
        layout(animated: true)
    }

    // MARK: - Layout

    func setExpanded(_ expanded: Bool) {
        guard isExpanded != expanded else {
            layout(animated: true)
            return
        }
        isExpanded = expanded
        layout(animated: true)
    }

    func layout(animated: Bool) {
        let frame = currentFrame()
        if animated {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.18
                ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                panel.animator().setFrame(frame, display: true)
            }
        } else {
            panel.setFrame(frame, display: true)
        }
        hosting.frame = NSRect(origin: .zero, size: frame.size)
    }

    private func currentFrame() -> NSRect {
        let screen = currentScreen()
        let vis = screen.visibleFrame
        let placement = resolvedPlacement(in: vis)
        let edge = placement.edge

        if isExpanded && !isDragging {
            let width = iconSize + gap + cardWidth
            let height = max(iconSize, cardHeight)
            switch edge {
            case .right:
                return NSRect(x: vis.maxX - width, y: clampY(placement.offset, height: height, in: vis), width: width, height: height)
            case .left:
                return NSRect(x: vis.minX, y: clampY(placement.offset, height: height, in: vis), width: width, height: height)
            case .top:
                return NSRect(x: clampX(placement.offset, width: width, in: vis), y: vis.maxY - height, width: width, height: height)
            case .bottom:
                return NSRect(x: clampX(placement.offset, width: width, in: vis), y: vis.minY, width: width, height: height)
            }
        } else {
            switch edge {
            case .right:
                return NSRect(x: vis.maxX - iconSize, y: clampY(placement.offset, height: iconSize, in: vis), width: iconSize, height: iconSize)
            case .left:
                return NSRect(x: vis.minX, y: clampY(placement.offset, height: iconSize, in: vis), width: iconSize, height: iconSize)
            case .top:
                return NSRect(x: clampX(placement.offset, width: iconSize, in: vis), y: vis.maxY - iconSize, width: iconSize, height: iconSize)
            case .bottom:
                return NSRect(x: clampX(placement.offset, width: iconSize, in: vis), y: vis.minY, width: iconSize, height: iconSize)
            }
        }
    }

    /// 默认右边略偏下。offset == -1 表示尚未设置，按默认计算。
    private func resolvedPlacement(in vis: NSRect) -> OverlayPlacement {
        var placement = store.overlayPlacement
        if placement.offset < 0 {
            let defaultY = vis.midY - iconSize / 2 - vis.height * 0.08
            placement.offset = defaultY
            placement.edge = .right
        }
        return placement
    }

    private func clampY(_ raw: CGFloat, height: CGFloat, in vis: NSRect) -> CGFloat {
        min(max(raw, vis.minY), vis.maxY - height)
    }

    private func clampX(_ raw: CGFloat, width: CGFloat, in vis: NSRect) -> CGFloat {
        min(max(raw, vis.minX), vis.maxX - width)
    }

    private func currentScreen() -> NSScreen {
        if let panel, let screen = screenContaining(NSPoint(x: panel.frame.midX, y: panel.frame.midY)) {
            return screen
        }
        return NSScreen.main ?? NSScreen.screens[0]
    }

    private func screenContaining(_ point: NSPoint) -> NSScreen? {
        NSScreen.screens.first { NSMouseInRect(point, $0.frame, false) }
    }

    private func setupPanel() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: iconSize, height: iconSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isMovableByWindowBackground = false
        panel.ignoresMouseEvents = false
        panel.animationBehavior = .none
        panel.acceptsMouseMovedEvents = true

        let root = OverlayRootView(controller: self)
        let hosting = NSHostingView(rootView: root)
        hosting.wantsLayer = true
        hosting.layer?.backgroundColor = NSColor.clear.cgColor
        hosting.autoresizingMask = [.width, .height]
        panel.contentView = hosting

        self.panel = panel
        self.hosting = hosting
    }
}
