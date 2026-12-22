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
}
