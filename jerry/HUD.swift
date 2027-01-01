import AppKit

// A small, click-through message near the bottom of the screen.
// Plain AppKit with fixed frames: no Auto Layout, so it can't loop on window sizing.
enum HUD {
    private static var panel: NSPanel?
    private static let label = NSTextField(labelWithString: "")
    private static var hide: DispatchWorkItem?
    private static var canvas: NSPanel?
    private static let stroke = CAShapeLayer()

    // Live preview of the stroke being drawn. Points are fractions of the trackpad.
    static func draw(_ points: [CGPoint]) {
        guard UserDefaults.standard.object(forKey: "hud") as? Bool ?? true,
              let screen = NSScreen.main, let first = points.first else { return }
        let size = NSSize(width: 240, height: 150)
        let p = canvas ?? makeCanvas(size)
        canvas = p
        let path = CGMutablePath()
        let scaled = { (q: CGPoint) in CGPoint(x: q.x * size.width, y: q.y * size.height) }
        path.move(to: scaled(first))
        for q in points.dropFirst() { path.addLine(to: scaled(q)) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        stroke.path = path
        CATransaction.commit()
        if !p.isVisible {
            p.setFrameOrigin(NSPoint(x: screen.frame.midX - size.width / 2, y: screen.visibleFrame.minY + 130))
            p.orderFrontRegardless()
        }
    }

    static func endDraw() { canvas?.orderOut(nil) }

    private static func makeCanvas(_ size: NSSize) -> NSPanel {
        let p = makeBase(NSRect(origin: .zero, size: size))
        let view = NSView(frame: NSRect(origin: .zero, size: size))
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor(white: 0.1, alpha: 0.75).cgColor
        view.layer?.cornerRadius = 14
        stroke.strokeColor = NSColor.white.cgColor
        stroke.fillColor = nil
        stroke.lineWidth = 3
        stroke.lineCap = .round
        stroke.lineJoin = .round
        view.layer?.addSublayer(stroke)
        p.contentView = view
        return p
    }

    static func show(_ text: String) {
        DispatchQueue.main.async {
            guard UserDefaults.standard.object(forKey: "hud") as? Bool ?? true,
            let screen = NSScreen.main else { return }
            let p = panel ?? makePanel()
            panel = p

            label.stringValue = text
            label.sizeToFit()
            let text = label.frame.size
            let size = NSSize(width: ceil(text.width) + 36, height: ceil(text.height) + 18)
            label.setFrameOrigin(NSPoint(x: 18, y: 9))
            p.setFrame(NSRect(x: (screen.frame.midX - size.width / 2).rounded(), y: screen.visibleFrame.minY + 80, width: size.width, height: size.height), display: true)
            p.contentView?.layer?.cornerRadius = size.height / 2
            p.orderFrontRegardless()

            hide?.cancel()
            let work = DispatchWorkItem { p.orderOut(nil) }
            hide = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9, execute: work)
        }
    }

    private static func makePanel() -> NSPanel {
        let p = makeBase(NSRect(x: 0, y: 0, width: 100, height: 36))
        let background = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 36))
        background.wantsLayer = true
        background.layer?.backgroundColor = NSColor(white: 0.1, alpha: 0.85).cgColor
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .white
        background.addSubview(label)
        p.contentView = background
        return p
    }

    private static func makeBase(_ frame: NSRect) -> NSPanel {
        let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.level = .statusBar
        p.ignoresMouseEvents = true
        p.hidesOnDeactivate = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        return p
    }
}
