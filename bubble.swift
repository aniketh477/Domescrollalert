import AppKit

// Daemon that stays running.
// SIGUSR1 → show bubble, SIGUSR2 → hide bubble.
let daemonPidFile = "/tmp/claude_bubble_daemon.pid"

class CircleView: NSView {
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(ovalIn: bounds.insetBy(dx: 3, dy: 3))
        NSColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 0.93).setFill()
        path.fill()
        NSColor(white: 0.42, alpha: 1).setStroke()
        path.lineWidth = 1.5
        path.stroke()
    }
    override func mouseDown(with event: NSEvent) {}
}

class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: FloatingPanel!
    var emojiLabel: NSTextField!
    var autoCloseTimer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        // Save daemon PID
        try? "\(ProcessInfo.processInfo.processIdentifier)".write(
            toFile: daemonPidFile, atomically: true, encoding: .utf8)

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

        let click = NSClickGestureRecognizer(target: self, action: #selector(hideBubble))
        cv.addGestureRecognizer(click)

        // Snap to edge on drag end
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self, NSEvent.pressedMouseButtons == 0 else { return }
            self.snapToEdge(screenFrame: sf, size: S)
        }

        // Start hidden
        panel.orderOut(nil)

        // Signal handlers
        signal(SIGUSR1) { _ in
            DispatchQueue.main.async {
                (NSApp.delegate as? AppDelegate)?.showBubble()
            }
        }
        signal(SIGUSR2) { _ in
            DispatchQueue.main.async {
                (NSApp.delegate as? AppDelegate)?.hideBubble()
            }
        }
    }

    func showBubble() {
        autoCloseTimer?.invalidate()
        NSSound(named: NSSound.Name("Glass"))?.play()
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        pulse(step: 0, sizes: [30, 37, 44, 37, 33, 30])
        autoCloseTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: false) { [weak self] _ in
            self?.hideBubble()
        }
    }

    @objc func hideBubble() {
        autoCloseTimer?.invalidate()
        panel.orderOut(nil)
    }

    func pulse(step: Int, sizes: [CGFloat]) {
        guard step < sizes.count, panel.isVisible else { return }
        emojiLabel.font = .systemFont(ofSize: sizes[step])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            self.pulse(step: step + 1, sizes: sizes)
        }
    }

    func snapToEdge(screenFrame sf: NSRect, size S: CGFloat) {
        guard panel.isVisible, let f = panel?.frame else { return }
        let newX: CGFloat = f.midX < sf.midX ? sf.minX + 24 : sf.maxX - S - 24
        let newY = max(sf.minY + 10, min(f.minY, sf.maxY - S - 10))
        if abs(f.minX - newX) > 2 {
            panel.setFrameOrigin(NSPoint(x: newX, y: newY))
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
