import AppKit

class KeyPanel: NSPanel {
    var intercept: ((NSEvent) -> Bool)?
    var flags: ((NSEvent.ModifierFlags) -> Void)?
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.type == .keyDown && event.modifierFlags.contains(.command), intercept?(event) == true { return true }
        return super.performKeyEquivalent(with: event)
    }
    override func sendEvent(_ event: NSEvent) {
        if event.type == .flagsChanged { flags?(event.modifierFlags) }
        if event.type == .keyDown, intercept?(event) == true { return }
        super.sendEvent(event)
    }

    init(title: String, size: NSSize, floating: Bool = false) {
        let style: StyleMask = floating ? [.borderless, .nonactivatingPanel] : [.titled, .closable, .nonactivatingPanel]
        super.init(contentRect: NSRect(origin: .zero, size: size), styleMask: style, backing: .buffered, defer: false)
        self.title = title
        isReleasedWhenClosed = false
        level = .floating
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = false
        worksWhenModal = true
        isFloatingPanel = true
        animationBehavior = .none
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hasShadow = true
        if floating { isOpaque = false; backgroundColor = .clear }
    }

    func installMaterial(behind view: NSView) {
        let glass = NSVisualEffectView(frame: NSRect(origin: .zero, size: frame.size))
        glass.blendingMode = .behindWindow
        glass.material = .popover
        glass.state = .active
        glass.maskImage = Self.roundedMask()
        glass.wantsLayer = true
        glass.layer?.cornerRadius = Style.panelRadius
        glass.layer?.masksToBounds = true
        contentView = glass
        view.frame = glass.bounds
        view.autoresizingMask = [.width, .height]
        glass.addSubview(view)
    }

    private static func roundedMask() -> NSImage {
        // Only the rounded corners should cut through the effect.
        let radius = Style.panelRadius
        let side = 2 * radius + 1
        let mask = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        mask.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        mask.resizingMode = .stretch
        return mask
    }
}
