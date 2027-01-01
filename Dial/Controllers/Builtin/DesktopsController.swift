//
//  DesktopsController.swift
//  Dial
//

import Foundation
import SFSafeSymbols
import AppKit

class DesktopsController: BuiltinController {
    static let instance: DesktopsController = .init()
    
    var id: ControllerID = .builtin(.desktops)
    var name: String? = String(localized: .init("Controllers/Default/Desktops: Name", defaultValue: "Desktops"))
    var symbol: SFSymbol = .rectangleSplit3x1
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/Desktops: Abstraction", defaultValue: """
You can switch Spaces through this controller.
""")),
        warning: .init(localized: .init("Controllers/Builtin/Desktops: Warning", defaultValue: """
Turn on Mission Control shortcuts for Move left a space and Move right a space.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/Desktops: Rotate Clockwisely", defaultValue: """
Move right a space with Control-Right Arrow.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Desktops: Rotate Counterclockwisely", defaultValue: """
Move left a space with Control-Left Arrow.
""")),
        
        press: .init(localized: .init("Controllers/Builtin/Desktops: Press", defaultValue: """
Open Mission Control with Control-Up Arrow.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/Desktops: Press and Rotate Clockwisely", defaultValue: """
Move right a space with Control-Right Arrow.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Desktops: Press and Rotate Counterclockwisely", defaultValue: """
Move left a space with Control-Left Arrow.
"""))
    )
    
    var haptics: Bool = true
    var rotationType: Rotation.RawType = .stepping
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        if !isDoubleClick {
            Input.postKeys([.keyUpArrow], modifiers: [.control])
        }
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .stepping(let direction):
            let key: Input = direction == .clockwise ? .keyRightArrow : .keyLeftArrow
            Input.postKeys([key], modifiers: [.control])
            callback.device.buzz()
        default:
            break
        }
    }
}
