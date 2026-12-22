import AppKit

final class MainPanel: PluginPanel {
    init() {
        super.init(height: 490)
        label("JSON 文本", y: 17)
        let text = editor("JSON 文本", y: 49, height: 377)
        text.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        initialFirstResponder = text
        let status = self.status
        status.stringValue = "仅本机处理 · 最多 512 KB"
        status.place(20, 448, 246, 23)
        func format(_ pretty: Bool) {
            do {
                let result = try JSONFormat.format(text.string, pretty: pretty)
                let range = NSRange(location: 0, length: (text.string as NSString).length)
                text.insertText(result, replacementRange: range)
                text.scrollRangeToVisible(NSRange(location: 0, length: 0))
                status.stringValue = pretty ? "已格式化" : "已压缩"
            } catch JSONFormat.Problem.tooLarge { status.stringValue = "内容过大，请缩短后重试。" }
            catch { status.stringValue = "JSON 格式无效，已保留原文。" }
        }
        button("复制", x: 278, width: 80) { [weak self] in self?.copy(text.string) }
        button("压缩", x: 366, width: 80) { format(false) }
        button("格式化  ⌘↩", x: 454, width: 130, primary: true) { format(true) }
        submit = { format(true) }
    }
}
