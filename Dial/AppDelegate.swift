//
//  AppDelegate.swift
//  Dial
//
//  Created by KrLite on 2024/3/22.
//

import Foundation
import AppKit
import Defaults

final class MenuBarVisibility: ObservableObject {
    static let shared = MenuBarVisibility()
    
    @Published private(set) var isInserted: Bool = true
    
    private init() {
        refresh()
        
        Task { @MainActor in
            for await _ in Defaults.updates(.menuBarItemEnabled) {
                self.refresh()
            }
        }
        
        Task { @MainActor in
            for await _ in Defaults.updates(.menuBarItemAutoHidden) {
                self.refresh()
            }
        }
        
        Task { @MainActor in
            for await _ in observationTrackingStream({ dial.hardware.connectionStatus }) {
                self.refresh()
            }
        }
    }
    
    func refresh() {
        let enabled = Defaults[.menuBarItemEnabled]
        let autoHidden = Defaults[.menuBarItemAutoHidden]
        let connected = dial.hardware.connectionStatus.isConnected
        isInserted = enabled && !(autoHidden && !connected)
        if isInserted {
            MenuBarIconInstaller.install()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        // Force load dial instance
        _ = dial
        _ = MenuBarVisibility.shared
        DialBatteryMonitor.shared.start()
        PermissionsManager.requestAccess()
        MenuBarIconInstaller.install()
        
        if Defaults[.automaticallyChecksForUpdates] {
            UpdateChecker.check(presentResult: false)
        }
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        NSApp.setActivationPolicy(.accessory)
        return false
    }
    
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        MenuBarVisibility.shared.refresh()
        if !MenuBarVisibility.shared.isInserted {
            openSettings()
        }
        return true
    }
    
    private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }
}
