import AppKit

final class HoldHUD {
    private let window: NSPanel
    private let ring: ProgressRingView

    init() {
        ring = ProgressRingView(frame: NSRect(x: 0, y: 0, width: 150, height: 150))
        window = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 150, height: 150),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating
        window.hasShadow = true
        window.ignoresMouseEvents = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = ring
    }

    func update(progress: Double) {
        ring.progress = progress
        ring.needsDisplay = true
        if !window.isVisible {
            positionAndShow()
        }
    }

    func hide() {
        window.orderOut(nil)
    }

    private func positionAndShow() {
        let screen = NSScreen.main ?? NSScreen.screens.first
        guard let screen else { return }
        let rect = screen.visibleFrame
        let origin = NSPoint(
            x: rect.midX - window.frame.width / 2,
            y: rect.midY - window.frame.height / 2
        )
        window.setFrameOrigin(origin)
        window.orderFrontRegardless()
    }
}

final class ProgressRingView: NSView {
    var progress: Double = 0

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        NSColor(calibratedWhite: 0.08, alpha: 0.92).setFill()
        NSBezierPath(ovalIn: bounds).fill()

        let inset = bounds.insetBy(dx: 16, dy: 16)
        NSColor(calibratedWhite: 1, alpha: 0.18).setStroke()
        let track = NSBezierPath(ovalIn: inset)
        track.lineWidth = 7
        track.stroke()

        NSColor.controlAccentColor.setStroke()
        let start = CGFloat(-Double.pi / 2)
        let end = start + CGFloat(2 * Double.pi * progress)
        let arc = NSBezierPath()
        arc.appendArc(withCenter: NSPoint(x: bounds.midX, y: bounds.midY),
                      radius: inset.width / 2,
                      startAngle: start * 180 / CGFloat(Double.pi),
                      endAngle: end * 180 / CGFloat(Double.pi),
                      clockwise: false)
        arc.lineWidth = 7
        arc.lineCapStyle = .round
        arc.stroke()

        let text = "Hold ⌘Q"
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: NSColor.white,
            .font: NSFont.systemFont(ofSize: 16, weight: .semibold)
        ]
        let size = text.size(withAttributes: attributes)
        text.draw(at: NSPoint(x: bounds.midX - size.width / 2,
                              y: bounds.midY - size.height / 2),
                  withAttributes: attributes)
    }
}
