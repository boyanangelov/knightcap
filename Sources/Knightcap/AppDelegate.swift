import AppKit
import SwiftUI
import Carbon.HIToolbox
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: FloatingPanel!
    private var hotKey: HotKey?
    private let state = AppState()
    private var loginItem: NSMenuItem?
    private var onTopItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMainMenu()

        panel = FloatingPanel(contentView: NSHostingView(rootView: ContentView(state: state, onToggleAlwaysOnTop: { [weak self] in
            self?.toggleAlwaysOnTop()
        })))

        hotKey = HotKey(keyCode: UInt32(kVK_ANSI_P), modifiers: UInt32(optionKey | cmdKey)) { [weak self] in
            DispatchQueue.main.async { self?.panel.toggle() }
        }

        panel.show()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        panel.show()
        return true
    }

    private func buildMainMenu() {
        let menu = NSMenu()

        // App menu
        let appMenu = NSMenu()
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = appMenu
        let login = NSMenuItem(title: "Start at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        appMenu.addItem(login)
        loginItem = login
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit Knightcap", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        // Edit menu
        let edit = NSMenu(title: "Edit")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        for (title, cmd, key) in [("Undo", "undo:", "z"), ("Cut", "cut:", "x"), ("Copy", "copy:", "c"), ("Paste", "paste:", "v"), ("Select All", "selectAll:", "a")] {
            edit.addItem(withTitle: title, action: Selector(cmd), keyEquivalent: key)
        }

        // View menu
        let view = NSMenu(title: "View")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = view
        for (i, route) in Route.allCases.enumerated() {
            let item = NSMenuItem(title: route.menuTitle, action: #selector(openRoute(_:)), keyEquivalent: "\(i + 1)")
            item.target = self
            item.representedObject = route.rawValue
            view.addItem(item)
        }
        view.addItem(.separator())
        let reload = NSMenuItem(title: "Reload", action: #selector(reloadPage), keyEquivalent: "r")
        reload.target = self
        view.addItem(reload)
        let onTop = NSMenuItem(title: "Always on Top", action: #selector(toggleAlwaysOnTop), keyEquivalent: "t")
        onTop.target = self
        onTop.state = state.alwaysOnTop ? .on : .off
        view.addItem(onTop)
        onTopItem = onTop

        // Window menu
        let windows = NSMenu(title: "Window")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = windows
        windows.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windows.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")

        NSApp.mainMenu = menu
    }

    @objc private func openRoute(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String, let route = Route(rawValue: raw) {
            state.route = route
        }
        panel.show()
    }

    @objc private func toggleAlwaysOnTop() {
        state.alwaysOnTop.toggle()
        panel.setAlwaysOnTop(state.alwaysOnTop)
        onTopItem?.state = state.alwaysOnTop ? .on : .off
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Couldn't change Start at Login"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
        loginItem?.state = service.status == .enabled ? .on : .off
    }

    @objc private func reloadPage() {
        state.reloadToken += 1
        panel.show()
    }
}
