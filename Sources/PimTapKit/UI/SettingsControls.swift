import AppKit

final class Check: NSButton {
    override var acceptsFirstResponder: Bool { isEnabled }
    var change: ((Bool) -> Void)?
    init(_ text: String, value: Bool, action: @escaping (Bool) -> Void) {
        super.init(frame: .zero)
        setButtonType(.switch)
        title = text
        state = value ? .on : .off
        target = self
        self.action = #selector(changed)
        change = action
        font = .systemFont(ofSize: 14)
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc func changed() { change?(state == .on) }
}

final class Picker: NSPopUpButton {
    private let change: (Int) -> Void
    init(_ titles: [String], selected: Int, change: @escaping (Int) -> Void) {
        self.change = change
        super.init(frame: .zero, pullsDown: false)
        isBordered = false
        font = .systemFont(ofSize: 12.5, weight: .medium)
        addItems(withTitles: titles)
        selectItem(at: selected)
        target = self
        action = #selector(changed)
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func changed() { change(indexOfSelectedItem) }
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: Style.selectionRadius, yRadius: Style.selectionRadius)
        Style.soft.setFill()
        path.fill()
        if NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast {
            NSColor.labelColor.setStroke()
            path.stroke()
        }
        super.draw(dirtyRect)
    }
}

final class SettingsAction: Button {
    var primary = false
    override var acceptsFirstResponder: Bool { isEnabled }
    override func draw(_ dirtyRect: NSRect) {
        guard primary && currentlySelected && isEnabled else { super.draw(dirtyRect); return }
        Style.selected.withAlphaComponent(isHighlighted ? 0.75 : hover ? 0.9 : 1).setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: Style.selectionRadius, yRadius: Style.selectionRadius).fill()
        let text = NSAttributedString(string: title, attributes: [.font: NSFont.systemFont(ofSize: 13, weight: .medium), .foregroundColor: Style.selectedText])
        text.draw(at: NSPoint(x: floor(bounds.midX - text.size().width / 2), y: floor(bounds.midY - text.size().height / 2)))
    }
}

final class PreferenceSwitch: NSSwitch {
    init() {
        super.init(frame: .zero)
        focusRingType = .exterior
        target = self
        action = #selector(applyChange)
    }
    required init?(coder: NSCoder) { fatalError() }
    override var acceptsFirstResponder: Bool { isEnabled }

    // The regular switch grew from 38 to 54 points with Liquid Glass.
    func position(right: CGFloat, y: CGFloat) {
        place(right - 56, y, 56, 27)
    }

    var changed: ((Bool) -> Bool)?
    @objc func applyChange() {
        if changed?(state == .on) == false { state = state == .on ? .off : .on }
    }
}

final class SettingsForm: Canvas {
    let width: CGFloat = 496
    var y: CGFloat = 2
    func reset() {
        subviews.forEach { $0.removeFromSuperview() }
        y = 12
    }
    func add(_ item: NSView, x: CGFloat = 0, width: CGFloat? = nil, height: CGFloat = 31, advance: CGFloat = 36) {
        addSubview(item)
        item.place(x, y, width ?? self.width - x, height)
        y += advance
    }
    func title(_ text: String, small: Bool = false) {
        add(Style.label(text, size: small ? 13 : 15, weight: .semibold), height: 22, advance: small ? 24 : 27)
    }
    func paragraph(_ text: String, color: NSColor = Style.muted) {
        let label = Style.paragraph(text, size: 12, color: color)
        let size = label.cell?.cellSize(forBounds: NSRect(x: 0, y: 0, width: width - 8, height: 10000))
        let height = max(20, ceil(size?.height ?? 0) + 3)
        add(label, width: width - 8, height: height, advance: height + 8)
    }
    @discardableResult
    func button(_ text: String, icon: String? = nil, x: CGFloat = 0, width: CGFloat = 136, advance: CGFloat = 37,
                emphasis: Bool = false, destructive: Bool = false, handler: @escaping () -> Void) -> Button {
        let button = SettingsAction(text, icon: icon, hint: text, size: 13, handler: handler)
        button.soft = icon == nil || emphasis
        button.useTint = !destructive && (icon != nil || emphasis)
        button.plainColor = destructive ? .systemRed : .labelColor
        button.font = .systemFont(ofSize: 12.5, weight: .medium)
        button.primary = emphasis
        button.currentlySelected = emphasis
        add(button, x: x, width: width, advance: advance)
        return button
    }
    func rule() {
        y += 7
        add(Line(), height: 1, advance: 16)
    }
    func toggle(_ title: String, detail: String, value: Bool, action: @escaping (Bool) -> Bool) {
        let control = PreferenceSwitch()
        control.state = value ? .on : .off
        control.changed = action
        control.setAccessibilityLabel(title)
        control.setAccessibilityHelp(detail)
        switchRow(title, detail: Style.label(detail, size: 11.5, color: Style.muted), control: control)
    }
    func switchRow(_ title: String, detail: NSTextField, control: PreferenceSwitch, link: Button? = nil) {
        add(Line(), height: 1, advance: 0)
        let label = Style.label(title, size: 13, weight: .medium)
        install(label, detail, control)
        let textWidth = width - (link == nil ? 70 : 198)
        label.place(0, y + 5, textWidth, 19)
        detail.place(0, y + 23, textWidth, 19)
        link?.place(width - 184, y + 8, 118, 31)
        control.position(right: width, y: y + 10)
        y += 50
    }
    func label(_ text: String, x: CGFloat = 0, width: CGFloat, detail: Bool = false) {
        let label = Style.label(text, size: 13, weight: detail ? .regular : .medium, color: detail ? .secondaryLabelColor : .labelColor, truncate: .byTruncatingMiddle)
        label.toolTip = text
        addSubview(label)
        label.place(x, y + 5, width, 21)
    }
}
