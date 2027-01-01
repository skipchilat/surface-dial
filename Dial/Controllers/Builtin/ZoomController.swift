//
//  ZoomController.swift
//  Dial
//

import Foundation
import SFSafeSymbols
import AppKit

class ZoomController: BuiltinController {
    static let instance: ZoomController = .init()
    
    var id: ControllerID = .builtin(.zoom)
    var name: String? = String(localized: .init("Controllers/Default/Zoom: Name", defaultValue: "Zoom"))
    var symbol: SFSymbol = .plusMagnifyingglass
    
    var controllerDescription: ControllerDescription = .init(
        abstraction: .init(localized: .init("Controllers/Builtin/Zoom: Abstraction", defaultValue: """
You can zoom the frontmost app through this controller.
""")),
        
        rotateClockwisely: .init(localized: .init("Controllers/Builtin/Zoom: Rotate Clockwisely", defaultValue: """
Zoom in with Command-Equals.
""")),
        rotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Zoom: Rotate Counterclockwisely", defaultValue: """
Zoom out with Command-Minus.
""")),
        
        press: .init(localized: .init("Controllers/Builtin/Zoom: Press", defaultValue: """
Reset zoom with Command-0.
""")),
        
        pressAndRotateClockwisely: .init(localized: .init("Controllers/Builtin/Zoom: Press and Rotate Clockwisely", defaultValue: """
Zoom in with Command-Equals.
""")),
        pressAndRotateCounterclockwisely: .init(localized: .init("Controllers/Builtin/Zoom: Press and Rotate Counterclockwisely", defaultValue: """
Zoom out with Command-Minus.
"""))
    )
    
    var haptics: Bool = false
    var rotationType: Rotation.RawType = .continuous
    
    func onClick(isDoubleClick: Bool, interval: TimeInterval?, _ callback: SurfaceDial.Callback) {
        if !isDoubleClick {
            Input.postKeys([.key0], modifiers: [.command])
        }
    }
    
    func onRotation(
        rotation: Rotation, totalDegrees: Int,
        buttonState: Hardware.ButtonState, interval: TimeInterval?, duration: TimeInterval,
        _ callback: SurfaceDial.Callback
    ) {
        switch rotation {
        case .continuous(let direction):
            let key: Input = direction == .clockwise ? .keyEquals : .keyMinus
            Input.postKeys([key], modifiers: [.command])
        default:
            break
        }
    }
}
