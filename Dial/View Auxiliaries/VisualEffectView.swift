//
//  VisualEffectView.swift
//  Dial
//
//  Created by KrLite on 2024/3/24.
//

import SwiftUI

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    var masksToCircle: Bool = false
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let visualEffectView = masksToCircle ? CircularVisualEffectView() : NSVisualEffectView()
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
        visualEffectView.state = NSVisualEffectView.State.active
        visualEffectView.isEmphasized = true
        return visualEffectView
    }
    
    func updateNSView(_ visualEffectView: NSVisualEffectView, context: Context) {
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
        (visualEffectView as? CircularVisualEffectView)?.updateCircleMask()
    }
}

private final class CircularVisualEffectView: NSVisualEffectView {
    override func layout() {
        super.layout()
        updateCircleMask()
    }
    
    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        updateCircleMask()
    }
    
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateCircleMask()
    }
    
    func updateCircleMask() {
        // A layer mask makes NSVisualEffectView edges jagged. maskImage keeps the alpha antialiased.
        layer?.mask = nil
        maskImage = Self.circleMask(size: bounds.size)
    }
    
    private static func circleMask(size: NSSize) -> NSImage? {
        guard size.width > 0, size.height > 0 else { return nil }
        
        return NSImage(size: size, flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(ovalIn: rect).fill()
            return true
        }
    }
}
