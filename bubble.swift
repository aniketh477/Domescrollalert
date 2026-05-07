import AppKit

// MARK: - Circular background view
class CircleView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(ovalIn: bounds.insetBy(dx: 3, dy: 3))
        NSColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 0.93).setFill()
        path.fill()
        NSColor(white: 0.42, alpha: 1).setStroke()
        path.lineWidth = 1.5
        path.stroke()
    }
    // Accept mouse events so drag works
    override func mouseDown(with event: NSEvent) {}
}

// MARK: - Panel subclass (allows key/main so it appears on screen)
class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

// MARK: - Delegate
class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: FloatingPanel!
    var emojiLabel: NSTextField!

    func applicationDidFinishLaunching(_ n: Notification) {
        let S: CGFloat = 80
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let sf = screen.visibleFrame
        let origin = NSPoint(x: sf.maxX - S - 24, y: sf.minY + 80)

        panel = FloatingPanel(
            contentRect: NSRect(x: origin.x, y: origin.y, width: S, height: S),
            styleMask: [.nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let cv = CircleView(frame: NSRect(x: 0, y: 0, width: S, height: S))
        panel.contentView = cv

        emojiLabel = NSTextField(labelWithString: "🚨")
        emojiLabel.font = .systemFont(ofSize: 30)
        emojiLabel.alignment = .center
        emojiLabel.frame = NSRect(x: 0, y: 12, width: S, height: S - 20)
        cv.addSubview(emojiLabel)

        // Click to dismiss
        let click = NSClickGestureRecognizer(target: self, action: #selector(dismiss))
        cv.addGestureRecognizer(click)

        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // Sound
        NSSound(named: NSSound.Name("Glass"))?.play()

        // Pulse
        pulse(step: 0, sizes: [30, 37, 44, 37, 33, 30])

        // Snap to edge on drag end — poll window position
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] t in
            guard let self = self else { t.invalidate(); return }
            if NSEvent.pressedMouseButtons == 0 {
                self.snapToEdge(screenFrame: sf, size: S)
            }
        }

        // Auto-close
        Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { _ in NSApp.terminate(nil) }
    }

    func pulse(step: Int, sizes: [CGFloat]) {
        guard step < sizes.count else { return }
        emojiLabel.font = .systemFont(ofSize: sizes[step])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            self.pulse(step: step + 1, sizes: sizes)
        }
    }

    func snapToEdge(screenFrame sf: NSRect, size S: CGFloat) {
        guard let f = panel?.frame else { return }
        let cx = f.midX
        let newX: CGFloat = cx < sf.midX ? sf.minX + 24 : sf.maxX - S - 24
        let newY = max(sf.minY + 10, min(f.minY, sf.maxY - S - 10))
        if abs(f.minX - newX) > 2 {
            panel.setFrameOrigin(NSPoint(x: newX, y: newY))
        }
    }

    @objc func dismiss() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // no Dock icon
let delegate = AppDelegate()
app.delegate = delegate
app.run()
