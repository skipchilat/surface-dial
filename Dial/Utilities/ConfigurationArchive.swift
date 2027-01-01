//
//  ConfigurationArchive.swift
//  Dial
//

import AppKit
import Defaults
import Foundation
import UniformTypeIdentifiers

struct GlobalConfigurationArchive: Codable {
    var globalHapticsEnabled: Bool
    var menuBarItemEnabled: Bool
    var menuBarItemAutoHidden: Bool
    var globalSensitivity: Sensitivity
    var globalDirection: Direction
    var dialMenuThickness: DialMenuThickness
    var dialMenuAnimation: DialMenuAnimation
    var dialMenuAppearsAtCursor: Bool
    
    static func current() -> GlobalConfigurationArchive {
        GlobalConfigurationArchive(
            globalHapticsEnabled: Defaults[.globalHapticsEnabled],
            menuBarItemEnabled: Defaults[.menuBarItemEnabled],
            menuBarItemAutoHidden: Defaults[.menuBarItemAutoHidden],
            globalSensitivity: Defaults[.globalSensitivity],
            globalDirection: Defaults[.globalDirection],
            dialMenuThickness: Defaults[.dialMenuThickness],
            dialMenuAnimation: Defaults[.dialMenuAnimation],
            dialMenuAppearsAtCursor: Defaults[.dialMenuAppearsAtCursor]
        )
    }
    
    func apply() {
        Defaults[.globalHapticsEnabled] = globalHapticsEnabled
        Defaults[.menuBarItemEnabled] = menuBarItemEnabled
        Defaults[.menuBarItemAutoHidden] = menuBarItemAutoHidden
        Defaults[.globalSensitivity] = globalSensitivity
        Defaults[.globalDirection] = globalDirection
        Defaults[.dialMenuThickness] = dialMenuThickness
        Defaults[.dialMenuAnimation] = dialMenuAnimation
        Defaults[.dialMenuAppearsAtCursor] = dialMenuAppearsAtCursor
    }
}

struct ControllersDataArchive: Codable {
    var activatedControllerIDs: [ControllerID]
    var inactivatedControllerIDs: [ControllerID]
    var currentControllerID: ControllerID?
    
    static func current() -> ControllersDataArchive {
        ControllersDataArchive(
            activatedControllerIDs: Defaults[.activatedControllerIDs],
            inactivatedControllerIDs: Defaults[.inactivatedControllerIDs],
            currentControllerID: Defaults[.currentControllerID]
        )
    }
    
    func apply() {
        Defaults[.activatedControllerIDs] = activatedControllerIDs
        Defaults[.inactivatedControllerIDs] = inactivatedControllerIDs
        Defaults[.currentControllerID] = currentControllerID
    }
}

enum ConfigurationArchive {
    static func exportGlobal() {
        NSApp.activate(ignoringOtherApps: true)
        export(GlobalConfigurationArchive.current(), suggestedName: "Dial Global Configurations.json")
    }
    
    static func exportControllers() {
        NSApp.activate(ignoringOtherApps: true)
        export(ControllersDataArchive.current(), suggestedName: "Dial Controllers Data.json")
    }
    
    static func importGlobal() {
        NSApp.activate(ignoringOtherApps: true)
        guard let archive: GlobalConfigurationArchive = importArchive() else { return }
        guard confirmOverwrite("global configurations") else { return }
        archive.apply()
    }
    
    static func importControllers() {
        NSApp.activate(ignoringOtherApps: true)
        guard let archive: ControllersDataArchive = importArchive() else { return }
        guard confirmOverwrite("controllers data") else { return }
        archive.apply()
    }
    
    private static func export<T: Encodable>(_ value: T, suggestedName: String) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = suggestedName
        panel.title = "Export"
        
        guard panel.runModal() == .OK, let url = panel.url else { return }
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(value).write(to: url, options: .atomic)
        } catch {
            presentError("Could not export the file.", error: error)
        }
    }
    
    private static func importArchive<T: Decodable>() -> T? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = "Import"
        
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            presentError("Could not import the file.", error: error)
            return nil
        }
    }
    
    private static func confirmOverwrite(_ name: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = "Replace \(name)?"
        alert.informativeText = "Importing will overwrite the current \(name)."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Import")
        alert.addButton(withTitle: "Cancel")
        return alert.runModal() == .alertFirstButtonReturn
    }
    
    private static func presentError(_ message: String, error: Error) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = error.localizedDescription
        alert.alertStyle = .warning
        alert.runModal()
    }
}
