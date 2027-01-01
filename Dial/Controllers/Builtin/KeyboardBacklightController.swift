//
//  KeyboardBacklightController.swift
//  Dial
//

import Foundation
import SFSafeSymbols
import AppKit

class KeyboardBacklightController: BuiltinController {
    static let instance: KeyboardBacklightController = .init()
    
    var id: ControllerID = .builtin(.keyboardBacklight)
    var name: String? = String(localized: .init("Controllers/Default/KeyboardBacklight: Name", defaultValue: "Keyboard Backlight"))
    var symbol: SFSymbol = .lightbulb
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Abstraction", defaultValue: """
You can control keyboard backlighting through this controller.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Rotate Clockwisely", defaultValue: """
Keyboard backlighting up.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Rotate Counterclockwisely", defaultValue: """
Keyboard backlighting down.
""")),
        
        press: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Press", defaultValue: """
Toggle keyboard backlighting.
""")),
        doublePress: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Double Press", defaultValue: """
Toggle keyboard backlighting.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Press and Rotate Clockwisely", defaultValue: """
Keyboard backlighting up.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/KeyboardBacklight: Press and Rotate Counterclockwisely", defaultValue: """
Keyboard backlighting down.
"""))
    )
    
    var haptics: Bool = false
    var rotationType: Rotation.RawType = .continuous
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        Input.postAuxKeys([Input.keyIlluminationToggle])
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .continuous(let direction):
            let key = direction == .clockwise ? Input.keyIlluminationUp : Input.keyIlluminationDown
            Input.postAuxKeys([key])
        default:
            break
        }
    }
}
