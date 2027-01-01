//
//  BrigntnessController.swift
//  Dial
//
//  Created by KrLite on 2024/3/21.
//

import Foundation
import SFSafeSymbols
import AppKit

class BrightnessController: BuiltinController {
    static let instance: BrightnessController = .init()
    
    var id: ControllerID = .builtin(.brightness)
    var name: String? = String(localized: .init("Controllers/Default/Brigshtnes: Name", defaultValue: "Brightness"))
    var symbol: SFSymbol = .sunMax
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/Brightness: Abstraction", defaultValue: """
You can control screen brightness through this controller.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/Brightness: Rotate Clockwisely", defaultValue: """
Screen brightness up.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Brightness: Rotate Counterclockwisely", defaultValue: """
Screen brightness down.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/Brightness: Press and Rotate Clockwisely", defaultValue: """
Screen brightness up in smaller steps.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Brightness: Press and Rotate Counterclockwisely", defaultValue: """
Screen brightness down in smaller steps.
"""))
    )
    
    var haptics: Bool = false
    var rotationType: Rotation.RawType = .continuous
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .continuous(let direction):
            let modifiers: NSEvent.ModifierFlags = buttonState == .pressed ? [.shift, .option] : []
            let key = direction == .clockwise ? Input.keyBrightnessUp : Input.keyBrightnessDown
            Input.postAuxKeys([key], modifiers: modifiers)
        default:
            break
        }
    }
}
