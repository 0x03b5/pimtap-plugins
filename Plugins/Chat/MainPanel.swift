import AppKit

final class MainPanel: PluginPanel, NSTextFieldDelegate {
    private let endpoint = NSTextField(), model = NSTextField(), key = NSSecureTextField()
    private let followUp = Check("附上上一轮问答", value: false) { _ in }
    private var previous: (String, String)?
    private var review: Dialog?
    private lazy var input = editor("问题", y: 334, height: 104)
    private lazy var output = editor("回答", y: 139, height: 157, editable: false)
    private lazy var send = button("核对发送  ⌘↩", x: 456, width: 128, primary: true) { [weak self] in self?.prepare() }
    private lazy var copyAnswer = button("复制回答", x: 360, width: 88) { [weak self] in
        guard let self else { return }
        copy(output.string)
    }

    init() {
        super.init(height: 507)
        surface.install(endpoint, model, key, followUp)
        endpoint.placeholderString = "Chat Completions 完整地址，如 https://…/v1/chat/completions"
        model.placeholderString = "模型名称"
        key.placeholderString = "API 密钥 · 关闭窗口即清除"
        for field in [endpoint, model, key] {
            field.setAccessibilityLabel(field.placeholderString)
            field.delegate = self
        }
        endpoint.place(20, 17, 564, 26)
        model.place(20, 55, 231, 26)
        key.place(261, 55, 323, 26)
        label("回答", y: 108)
        output.string = ""
        label("本次问题", y: 306)
        followUp.place(430, 302, 154, 26)
        followUp.isEnabled = false
        initialFirstResponder = input
        status.place(20, 465, 331, 23)
        status.stringValue = "默认只发本次问题。服务可能保留内容或计费。"
        copyAnswer.isEnabled = false
        submit = send.handler
    }

    func controlTextDidChange(_ notification: Notification) {
        if notification.object as? NSTextField === endpoint { key.stringValue = "" }
        resetAnswer()
    }

    private func resetAnswer() {
        previous = nil
        output.string = ""
        copyAnswer.isEnabled = false
        followUp.state = .off
        followUp.isEnabled = false
    }

    private func prepare() {
        guard !concealed else { return }
        if task != nil {
            stop()
            setBusy(false)
            status.stringValue = "已停止等待。已发出的内容无法撤回。"
            return
        }
        guard review == nil else { return }
        do {
            let payload = try ChatRequest(endpoint: endpoint.stringValue, model: model.stringValue, key: key.stringValue,
                                          question: input.string, previous: followUp.state == .on ? previous : nil)
            let sheet = Dialog("核对发送内容", size: NSSize(width: 548, height: 370), confirm: "确认发送")
            sheet.sharingType = .none
            let scroll = NSTextView.scrollableTextView()
            sheet.surface.addSubview(scroll)
            scroll.place(18, 16, 512, 251)
            if let text = scroll.documentView as? NSTextView {
                text.isEditable = false
                text.isRichText = false
                text.font = .systemFont(ofSize: 14)
                text.string = payload.review
            }
            _ = sheet.note("请核对目标地址。密钥将随请求发送至该服务，发出后无法撤回。", y: 279, height: 29, size: 12)
            sheet.routeReview()
            sheet.onResignKey = { [weak self, weak sheet] in
                guard let self, let sheet, review === sheet, sheet.completion != nil else { return }
                sheet.completion = nil
                sheet.end(false)
                review = nil
                ignoresMouseEvents = false
                conceal()
            }
            sheet.completion = { [weak self] accepted in
                guard let self else { return }
                review = nil
                ignoresMouseEvents = false
                makeKeyAndOrderFront(nil)
                if accepted { start(payload) }
            }
            // Do not let edits underneath the review change the destination or draft.
            ignoresMouseEvents = true
            review = sheet
            addChildWindow(sheet, ordered: .above)
            sheet.setFrameOrigin(NSPoint(x: frame.midX - sheet.frame.width / 2, y: frame.midY - sheet.frame.height / 2))
            sheet.makeKeyAndOrderFront(nil)
            sheet.makeFirstResponder(sheet.cancel)
        } catch { status.stringValue = (error as? ChatRequest.Problem)?.rawValue ?? "请检查问题与接口配置。" }
    }

    private func setBusy(_ busy: Bool) {
        send.title = busy ? "停止" : "核对发送  ⌘↩"
        send.setAccessibilityLabel(send.title)
        for field in [endpoint, model, key] { field.isEnabled = !busy }
        input.isEditable = !busy
    }

    private func start(_ payload: ChatRequest) {
        resetAnswer()
        setBusy(true)
        status.stringValue = "正在等待回答…"
        request(payload.request) { [weak self] response in
            guard let self else { return }
            setBusy(false)
            do {
                let answer = try ChatRequest.answer(response.get())
                previous = (payload.question, answer)
                output.string = answer
                input.string = ""
                followUp.isEnabled = true
                copyAnswer.isEnabled = true
                status.stringValue = "已收到回答。可输入新问题或勾选追问。"
                if !concealed { makeFirstResponder(input) }
            } catch { status.stringValue = (error as? ChatRequest.Problem)?.rawValue ?? "请求失败，请检查网络、接口、模型和密钥。" }
        }
    }

    override func finish() {
        review?.completion = nil
        review?.end(false)
        review = nil
        key.stringValue = ""
        input.string = ""
        resetAnswer()
        super.finish()
    }
}
