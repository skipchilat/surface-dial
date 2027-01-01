//
//  TabsController.swift
//  Dial
//

import Foundation
import SFSafeSymbols
import AppKit

class TabsController: BuiltinController {
    static let instance: TabsController = .init()
    
    var id: ControllerID = .builtin(.tabs)
    var name: String? = String(localized: .init("Controllers/Default/Tabs: Name", defaultValue: "Tabs"))
    var symbol: SFSymbol = .rectangleOnRectangle
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/Tabs: Abstraction", defaultValue: """
You can switch tabs in the frontmost app through this controller.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/Tabs: Rotate Clockwisely", defaultValue: """
Next tab with Control-Tab.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Tabs: Rotate Counterclockwisely", defaultValue: """
Previous tab with Control-Shift-Tab.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/Tabs: Press and Rotate Clockwisely", defaultValue: """
Next tab with Control-Tab.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Tabs: Press and Rotate Counterclockwisely", defaultValue: """
Previous tab with Control-Shift-Tab.
"""))
    )
    
    var haptics: Bool = true
    var rotationType: Rotation.RawType = .stepping
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .stepping(let direction):
            let modifiers: NSEvent.ModifierFlags = direction == .clockwise ? [.control] : [.control, .shift]
            Input.postKeys([.keyTab], modifiers: modifiers)
            callback.device.buzz()
        default:
            break
        }
    }
}
