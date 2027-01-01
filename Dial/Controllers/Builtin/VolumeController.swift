//
//  VolumeController.swift
//  Dial
//

import Foundation
import SFSafeSymbols
import AppKit

class VolumeController: BuiltinController {
    static let instance: VolumeController = .init()
    
    var id: ControllerID = .builtin(.volume)
    var name: String? = String(localized: .init("Controllers/Default/Volume: Name", defaultValue: "Volume"))
    var symbol: SFSymbol = .speakerWave3
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/Volume: Abstraction", defaultValue: """
You can control system volume through this controller.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/Volume: Rotate Clockwisely", defaultValue: """
System volume up.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Volume: Rotate Counterclockwisely", defaultValue: """
System volume down.
""")),
        
        press: .init(localized: .init("Controllers/Builtin/Volume: Press", defaultValue: """
Toggle system mute.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/Volume: Press and Rotate Clockwisely", defaultValue: """
System volume up in smaller steps.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Volume: Press and Rotate Counterclockwisely", defaultValue: """
System volume down in smaller steps.
"""))
    )
    
    var haptics: Bool = false
    var rotationType: Rotation.RawType = .continuous
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        if !isDoubleClick {
            Input.postAuxKeys([Input.keyMute])
        }
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .continuous(let direction):
            let modifiers: NSEvent.ModifierFlags = buttonState == .pressed ? [.shift, .option] : []
            let key = direction == .clockwise ? Input.keyVolumeUp : Input.keyVolumeDown
            Input.postAuxKeys([key], modifiers: modifiers)
        default:
            break
        }
    }
}
