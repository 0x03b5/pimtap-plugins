import AppKit
import Quartz

private final class DialogButton: Button {
    override var title: String { didSet { setAccessibilityLabel(title) } }
    override var acceptsFirstResponder: Bool { isEnabled }
    override func becomeFirstResponder() -> Bool { currentlySelected = true; return true }
    override func resignFirstResponder() -> Bool { currentlySelected = false; return true }
}

final class Dialog: KeyPanel, NSWindowDelegate {
    let surface = Canvas()
    let ok: Button = DialogButton("确定")
    let cancel: Button = DialogButton("取消")
    var completion: ((Bool) -> Void)?
    var handleKey: ((NSEvent) -> Bool)?
    var validate: (() -> Bool)?
    var defaultOK = false
    var onResignKey: (() -> Void)?
    func windowDidResignKey(_ notification: Notification) { onResignKey?() }

    init(_ title: String, size: NSSize, confirm: String? = nil) {
        super.init(title: title, size: size)
        delegate = self
        level = .floating
        surface.frame = NSRect(origin: .zero, size: size)
        surface.fill = .windowBackgroundColor
        contentView = surface
        if let confirm {
            ok.title = confirm
            cancel.plainColor = .labelColor
            cancel.soft = true
            ok.useTint = true
            ok.soft = true
            surface.install(cancel, ok)
            cancel.place(size.width - 221, size.height - 51, 82, 32)
            ok.place(size.width - 129, size.height - 51, 108, 32)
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
