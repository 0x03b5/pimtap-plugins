import AppKit

final class MainPanel: PluginPanel, NSTextFieldDelegate {
    private let amount = NSTextField(string: "100")
    private let from = NSPopUpButton(), to = NSPopUpButton()
    private let answer = Style.label("—", size: 26, weight: .semibold)
    private let date = Style.label(size: 12, color: Style.muted)
    private var rates: ExchangeRates?
    private var result = ""
    private lazy var refresh = button("获取汇率", x: 464, width: 120, primary: true) { [weak self] in self?.refreshRates() }
    private lazy var copyResult = button("复制结果", x: 354) { [weak self] in
        guard let self else { return }
        copy(result)
    }

    init() {
        super.init(height: 297)
        label("输入金额并选择币种", y: 18)
        surface.install(amount, from, to, answer, date)
        amount.setAccessibilityLabel("金额")
        amount.delegate = self
        amount.place(20, 54, 155, 28)
        initialFirstResponder = amount
        from.place(181, 52, 172, 31)
        to.place(408, 52, 176, 31)
        from.setAccessibilityLabel("原币种")
        to.setAccessibilityLabel("目标币种")
        populate(["USD", "CNY", "EUR", "GBP", "HKD", "JPY", "AUD", "CAD", "SGD", "KRW"])
        button("⇄", x: 360, y: 52, width: 40) { [weak self] in
            guard let self else { return }
            let old = from.indexOfSelectedItem
            from.selectItem(at: to.indexOfSelectedItem)
            to.selectItem(at: old)
            calculate()
        }.setAccessibilityLabel("交换币种")
        answer.place(20, 110, 560, 41)
        date.place(20, 157, 560, 22)
        label("获取完整汇率表后可离线换算。仅供参考，不含手续费。", y: 204).textColor = Style.muted
        status.place(20, 255, 326, 23)
        status.stringValue = "数据来源 · api.frankfurter.dev"
        copyResult.isEnabled = false
        submit = refresh.handler
    }

    private func populate(_ codes: [String]) {
        for picker in [from, to] {
            let selected = picker.selectedItem?.representedObject as? String ?? (picker === from ? "USD" : "CNY")
            picker.removeAllItems()
            for code in codes {
                let name = Locale(identifier: "zh_CN").localizedString(forCurrencyCode: code) ?? ""
                picker.addItem(withTitle: code + "  " + name)
                picker.lastItem?.representedObject = code
            }
            picker.selectItem(at: codes.firstIndex(of: selected) ?? -1)
            picker.target = self
            picker.action = #selector(calculate)
        }
    }

    func controlTextDidChange(_ obj: Notification) { calculate() }

    @objc private func calculate() {
        result = ""
        answer.stringValue = "—"
        date.stringValue = ""
        copyResult.isEnabled = false
        guard let rates else { return }
        guard let source = from.selectedItem?.representedObject as? String, let target = to.selectedItem?.representedObject as? String,
              let conversion = rates.convert(amount.stringValue, from: source, to: target) else {
            date.stringValue = "请选择可用币种并输入有效金额。"
            return
        }
        result = conversion.value.formatted(.number.locale(Locale(identifier: "en_US_POSIX")).grouping(.never).precision(.significantDigits(1...12)))
        answer.stringValue = result + " " + target
        date.stringValue = conversion.dates.isEmpty ? "同币种" : "参考汇率日期 · " + conversion.dates
        copyResult.isEnabled = true
    }

    private func refreshRates() {
        if task != nil {
            stop()
            refresh.title = "更新汇率"
            status.stringValue = "已停止更新。"
            return
        }
        status.stringValue = "正在获取汇率…"
        refresh.title = "停止"
        request(URLRequest(url: ExchangeRates.url)) { [weak self] response in
            guard let self else { return }
            refresh.title = "更新汇率"
            do {
                let table = try ExchangeRates(data: response.get())
                rates = table
                populate(table.codes)
                calculate()
                status.stringValue = "api.frankfurter.dev · \(table.codes.count) 种货币"
            } catch { status.stringValue = rates == nil ? "未获取到汇率，请稍后重试。" : "更新失败，仍使用本次窗口的旧汇率。" }
        }
    }
}
