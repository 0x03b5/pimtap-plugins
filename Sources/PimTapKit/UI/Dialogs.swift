import AppKit
import Quartz

final class DialogBadge: Canvas {
    init(image: NSImage?) {
        super.init(frame: .zero)
        let icon = NSImageView()
        icon.image = image
        icon.contentTintColor = .white
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.setAccessibilityElement(false)
        install(icon)
        icon.place(9, 9, 25, 25)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ dirtyRect: NSRect) {
        let base = NSColor.systemBlue
        let top = base.blended(withFraction: 0.24, of: .white) ?? base
        let bottom = base.blended(withFraction: 0.2, of: .black) ?? base
        NSGradient(starting: top, ending: bottom)?.draw(in: NSBezierPath(roundedRect: bounds, xRadius: 13, yRadius: 13), angle: 65)
    }
}

final class DialogButton: Button {
    var framed = false
    override var title: String { didSet { setAccessibilityLabel(title) } }
    override var acceptsFirstResponder: Bool { isEnabled }
    override func becomeFirstResponder() -> Bool { currentlySelected = true; return true }
    override func resignFirstResponder() -> Bool { currentlySelected = false; return true }

    override func draw(_ dirtyRect: NSRect) {
        guard framed else { super.draw(dirtyRect); return }
        let contrast = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
        let primary = prominent && (isEnabled || !contrast)
        let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 7, yRadius: 7)
        let accent = isEnabled ? Style.selected : Style.selected.withAlphaComponent(0.5)
        let fill: NSColor = primary ? accent : .controlBackgroundColor
        let text: NSColor = primary ? Style.selectedText : isEnabled ? .labelColor : .disabledControlTextColor
        fill.setFill()
        shape.fill()
        if isEnabled && (hover || isHighlighted) {
            text.withAlphaComponent(isHighlighted ? 0.18 : 0.08).setFill()
            shape.fill()
        }
        if !primary || contrast {
            (contrast ? NSColor.labelColor : Style.line).setStroke()
            shape.stroke()
        }
        let label = NSAttributedString(string: title, attributes: [.font: font ?? NSFont.systemFont(ofSize: 13), .foregroundColor: text])
        label.draw(at: NSPoint(x: floor(bounds.midX - label.size().width / 2), y: floor(bounds.midY - label.size().height / 2)))
    }

    override func drawFocusRingMask() {
        guard framed else { super.drawFocusRingMask(); return }
        NSBezierPath(roundedRect: bounds, xRadius: 7, yRadius: 7).fill()
    }
}

final class Dialog: KeyPanel, NSWindowDelegate {
    let surface: Canvas
    let ok = DialogButton(L.text("dialogs.ok"))
    let cancel = DialogButton(L.text("dialogs.cancel"))
    var completion: ((Bool) -> Void)?
    var handleKey: ((NSEvent) -> Bool)?
    var validate: (() -> Bool)?
    var defaultOK = false
    var onResignKey: (() -> Void)?
    func windowDidResignKey(_ notification: Notification) { onResignKey?() }

    init(_ title: String, size: NSSize, confirm: String? = nil, floating: Bool = false) {
        surface = floating ? FloatingSurface() : Canvas()
        super.init(title: title, size: size, floating: floating)
        delegate = self
        level = .floating
        surface.frame = NSRect(origin: .zero, size: size)
        if floating {
            installMaterial(behind: surface)
            isMovableByWindowBackground = true
            ok.framed = true
            cancel.framed = true
            ok.prominent = true
        } else {
            surface.fill = .windowBackgroundColor
            contentView = surface
        }
        if let confirm {
            ok.title = confirm
            cancel.plainColor = .labelColor
            cancel.soft = true
            ok.useTint = true
            ok.soft = true
            surface.install(cancel, ok)
            if floating {
                let line = Line()
                surface.addSubview(line)
                line.place(22, size.height - 70, size.width - 44, 1)
                layoutFloatingActions()
            } else {
                let width = min(max(108, ceil(ok.intrinsicContentSize.width) + 22), size.width - 134)
                cancel.place(size.width - width - 113, size.height - 51, 82, 32)
                ok.place(size.width - width - 21, size.height - 51, width, 32)
            }
            cancel.handler = { [weak self] in self?.end(false) }
            ok.handler = { [weak self] in self?.end(true) }
        }
        intercept = { [weak self] event in
            guard let self, (firstResponder as? NSTextView)?.hasMarkedText() != true else { return false }
            if handleKey?(event) == true { return true }
            guard event.modifierFlags.intersection([.command, .shift, .control, .option]).isEmpty else { return false }
            if event.keyCode == 53 { end(false); return true }
            if event.keyCode == 36 || event.keyCode == 76 {
                if !event.isARepeat { end(firstResponder === ok || (defaultOK && firstResponder !== cancel)) }
                return true
            }
            return false
        }
    }
    func layoutFloatingActions() {
        let y = surface.bounds.height - 54
        let width = max(58, ceil(ok.intrinsicContentSize.width) + 28)
        let cancelWidth = max(59, ceil(cancel.intrinsicContentSize.width) + 24)
        ok.place(surface.bounds.width - 22 - width, y, width, 32)
        cancel.place(ok.frame.minX - 9 - cancelWidth, y, cancelWidth, 32)
    }

    func addHeading(image: NSImage?, detail: String, height: CGFloat = 20) {
        let badge = DialogBadge(image: image)
        let heading = Style.label(title, size: 18, weight: .semibold)
        let subtitle = Style.paragraph(detail, color: Style.panelNote)
        surface.install(badge, heading, subtitle)
        badge.place(22, 25, 43, 43)
        heading.place(75, 22, surface.bounds.width - 97, 25)
        subtitle.place(75, 51, surface.bounds.width - 97, height)
    }

    /// These sheets are navigable even if full keyboard access is disabled
    /// in System Settings. Return on a checkbox never closes the sheet.
    func routeReview(_ choices: [Check] = []) {
        handleKey = { [weak self] event in
            guard let self else { return false }
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            let key = event.keyCode
            guard flags.isEmpty || (key == 48 && flags == .shift) else { return false }
            if let choice = firstResponder as? Check, [36, 76, 49].contains(key) {
                if !event.isARepeat { choice.performClick(nil) }
                return true
            }
            if key == 123 || key == 124 {
                makeFirstResponder(key == 124 && ok.isEnabled ? ok : cancel)
                return true
            }
            guard [48, 125, 126].contains(key) else { return false }
            let buttons: [NSButton] = [cancel] + choices + (ok.isEnabled ? [ok] : [])
            let index = buttons.firstIndex { $0 === firstResponder } ?? 0
            let delta = key == 126 || flags == .shift ? -1 : 1
            let next = buttons[(index + delta + buttons.count) % buttons.count]
            makeFirstResponder(next)
            next.scrollToVisible(next.bounds)
            return true
        }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool { end(false); return false }
    func end(_ accepted: Bool) {
        if accepted, validate?() == false { return }
        let callback = completion
        completion = nil
        parent?.removeChildWindow(self)
        orderOut(nil)
        callback?(accepted)
    }

    func note(_ text: String, y: CGFloat, height: CGFloat, size: CGFloat = 13, title: Bool = false) -> NSTextField {
        let label = Style.paragraph(text, size: size, weight: title ? .semibold : .regular, color: title ? .labelColor : .secondaryLabelColor)
        surface.addSubview(label)
        label.place(22, y, surface.bounds.width - 44, height)
        label.toolTip = text
        return label
    }
}
