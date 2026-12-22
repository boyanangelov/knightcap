import AppKit

/// Resizable square window that hides instead of closing and supports optional Always on Top.
final class FloatingPanel: NSWindow {
    init(contentView: NSView) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 560),
            styleMask: [.titled, .closable, .resizable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        title = "Knightcap"
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        level = .normal
        isReleasedWhenClosed = false
        isMovableByWindowBackground = true
        appearance = NSAppearance(named: .darkAqua)
        backgroundColor = NSColor(srgbRed: 0.067, green: 0.067, blue: 0.067, alpha: 1) // #111111 Cybernetic dark paper
        aspectRatio = NSSize(width: 1, height: 1)
        minSize = NSSize(width: 360, height: 360)
        self.contentView = contentView
        if !setFrameUsingName("KnightcapPanel") { center() }
        setFrameAutosaveName("KnightcapPanel")
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func performClose(_ sender: Any?) { hide() }

    func setAlwaysOnTop(_ onTop: Bool) {
        level = onTop ? .floating : .normal
        collectionBehavior = onTop ? [.canJoinAllSpaces, .fullScreenAuxiliary] : []
    }

    func show() {
        deminiaturize(nil)
        NSApp.activate(ignoringOtherApps: true)
        makeKeyAndOrderFront(nil)
    }

    func hide() { orderOut(nil) }

    func toggle() {
        if isVisible && isKeyWindow { hide() } else { show() }
    }
}
