//
//  DialApp.swift
//  Dial
//
//  Created by KrLite on 2024/3/20.
//

import SwiftUI
import AppKit
import MenuBarExtraAccess
import Defaults

var dial: SurfaceDial = .init()

var controllerNamePlaceholder: String = .init(localized: .init("Controller Name Placeholder", defaultValue: "New Controller"))

@main
struct DialApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var menuBarVisibility = MenuBarVisibility.shared
    @State var isMenuBarItemPresented: Bool = false
    
    var body: some Scene {
        Settings {
            SettingsView()
        }
        
        MenuBarExtra("Dial", image: "None", isInserted: Binding(
            get: { menuBarVisibility.isInserted },
            set: { _ in }
        )) {
            MenuBarMenuView()
        }
        .menuBarExtraStyle(.menu)
        .menuBarExtraAccess(isPresented: $isMenuBarItemPresented) { menuBarItem in
            MenuBarIconInstaller.attach(to: menuBarItem)
        }
    }
}

enum MenuBarIconInstaller {
    static func install(attempt: Int = 0) {
        if attach() { return }
        guard attempt < 25 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            install(attempt: attempt + 1)
        }
    }
    
    @discardableResult
    static func attach(to item: NSStatusItem? = nil) -> Bool {
        guard let item = item ?? currentStatusItem(), let button = item.button else {
            return false
        }
        
        if button.subviews.contains(where: { $0 is NSHostingView<MenuBarIconView> }) {
            item.length = 40
            return true
        }
        
        item.length = 40
        button.image = nil
        
        let view = NSHostingView(rootView: MenuBarIconView())
        view.frame = NSRect(x: 0, y: 0, width: 40, height: NSStatusBar.system.thickness)
        button.addSubview(view)
        return true
    }
    
    private static func currentStatusItem() -> NSStatusItem? {
        NSApp.windows
            .first { $0.className.contains("NSStatusBarWindow") }?
            .value(forKey: "statusItem") as? NSStatusItem
    }
}
