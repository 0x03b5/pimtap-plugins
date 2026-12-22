import AppKit

@main @MainActor
final class PluginMain: NSObject, NSApplicationDelegate {
    private var panel: MainPanel?
    static func main() {
        let app = NSApplication.shared
        let owner = PluginMain()
        app.delegate = owner
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(owner) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let edit = NSMenuItem()
        let actions = NSMenu(title: "编辑")
        for (title, action, key) in [("剪切", #selector(NSText.cut(_:)), "x"), ("复制", #selector(NSText.copy(_:)), "c"),
                                     ("粘贴", #selector(NSText.paste(_:)), "v"), ("全选", #selector(NSText.selectAll(_:)), "a")] {
            actions.addItem(withTitle: title, action: action, keyEquivalent: key)
        }
        edit.submenu = actions
        menu.addItem(edit)
        NSApp.mainMenu = menu
        let window = MainPanel()
        panel = window
        window.onClose = { NSApp.terminate(nil) }
        window.center()
        window.makeKeyAndOrderFront(nil)
        // The parent owns the only writer. EOF also closes the plugin after a host crash.
        FileHandle.standardInput.readabilityHandler = { [weak self] file in
            let data = file.availableData
            if data.isEmpty { file.readabilityHandler = nil }
            Task { @MainActor [weak self] in
                guard let window = self?.panel else { return }
                if data.isEmpty { window.finish() }
                else { (window.childWindows?.last ?? window).makeKeyAndOrderFront(nil) }
            }
        }
    }
}
