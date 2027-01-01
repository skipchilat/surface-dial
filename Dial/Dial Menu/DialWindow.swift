//
//  DialWindow.swift
//  Dial
//

import AppKit
import Defaults
import SwiftUI

final class DialWindow: NSWindow {
    static let innerDiameter: CGFloat = DialMenuView.innerDiameter
    
    let model = DialMenuModel()
    
    private var thickness: CGFloat {
        Defaults[.dialMenuThickness].value
    }
    
    var outerDiameter: CGFloat {
        Self.innerDiameter + thickness * 2
    }
    
    override var canBecomeKey: Bool { true }
    
    init(
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        let side = DialMenuView.innerDiameter + Defaults[.dialMenuThickness].value * 2 + DialMenuView.shadowPadding * 2
        let size = NSSize(width: side, height: side)
        super.init(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: style,
            backing: backingStoreType,
            defer: flag
        )
        
        let hostingView = NSHostingView(rootView: DialMenuView(model: model))
        hostingView.frame = NSRect(origin: .zero, size: size)
        contentView = hostingView
        
        hasShadow = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        ignoresMouseEvents = true
        isOpaque = false
        backgroundColor = .clear
        level = .screenSaver
        animationBehavior = .none
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }
    
    func show() {
        model.showDetails = true
        refreshSize()
        
        DispatchQueue.main.async {
            self.makeKeyAndOrderFront(nil)
            self.updatePosition()
            NSCursor.hide()
        }
    }
    
    func hide() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.model.showDetails = false
            
            DispatchQueue.main.asyncAfter(deadline: .now() + NSEvent.doubleClickInterval) {
                self.orderOut(nil)
                NSCursor.unhide()
            }
        }
    }
    
    func updatePosition() {
        refreshSize()
        
        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouseLocation, $0.frame, false) } ?? NSScreen.main
        
        guard let screen else {
            center()
            return
        }
        
        let screenFrame = screen.frame
        let frameSize = frame.size
        let appearsAtCursor = Defaults[.dialMenuAppearsAtCursor]
        
        let proposedCenter = appearsAtCursor
            ? mouseLocation
            : CGPoint(x: screenFrame.midX, y: screenFrame.midY)
        
        var origin = CGPoint(
            x: proposedCenter.x - frameSize.width / 2,
            y: proposedCenter.y - frameSize.height / 2
        )
        
        let pad = DialMenuView.shadowPadding
        origin.x = min(max(origin.x, screenFrame.minX - pad), screenFrame.maxX - frameSize.width + pad)
        origin.y = min(max(origin.y, screenFrame.minY - pad), screenFrame.maxY - frameSize.height + pad)
        
        let reached = (
            minX: origin.x + pad <= screenFrame.minX + 0.5,
            minY: origin.y + pad <= screenFrame.minY + 0.5,
            maxX: origin.x + frameSize.width - pad >= screenFrame.maxX - 0.5,
            maxY: origin.y + frameSize.height - pad >= screenFrame.maxY - 0.5
        )
        
        let offset = (Self.innerDiameter / 2) / sqrt(2)
        
        if reached.minX {
            if reached.minY {
                origin = CGPoint(x: screenFrame.minX - frameSize.width / 2 + offset, y: screenFrame.minY - frameSize.height / 2 + offset)
                model.radiansOffset = -.pi / 4
                model.iconDirection = .upper
            } else if reached.maxY {
                origin = CGPoint(x: screenFrame.minX - frameSize.width / 2 + offset, y: screenFrame.maxY - frameSize.height / 2 - offset)
                model.radiansOffset = -.pi / 4 * 3
                model.iconDirection = .lower
            } else {
                origin.x = screenFrame.minX - frameSize.width / 2 + offset
                model.radiansOffset = -.pi / 2
                model.iconDirection = .upper
            }
        } else if reached.maxX {
            if reached.minY {
                origin = CGPoint(x: screenFrame.maxX - frameSize.width / 2 - offset, y: screenFrame.minY - frameSize.height / 2 + offset)
                model.radiansOffset = .pi / 4
                model.iconDirection = .upper
            } else if reached.maxY {
                origin = CGPoint(x: screenFrame.maxX - frameSize.width / 2 - offset, y: screenFrame.maxY - frameSize.height / 2 - offset)
                model.radiansOffset = .pi / 4 * 3
                model.iconDirection = .lower
            } else {
                origin.x = screenFrame.maxX - frameSize.width / 2 - offset
                model.radiansOffset = .pi / 2
                model.iconDirection = .upper
            }
        } else if reached.minY {
            origin.y = screenFrame.minY - frameSize.height / 2 + offset
            model.radiansOffset = 0
            model.iconDirection = .upper
        } else if reached.maxY {
            origin.y = screenFrame.maxY - frameSize.height / 2 - offset
            model.radiansOffset = .pi
            model.iconDirection = .lower
        } else {
            model.radiansOffset = 0
            model.iconDirection = .upper
        }
        
        setFrameOrigin(origin)
    }
    
    private func refreshSize() {
        let side = outerDiameter + DialMenuView.shadowPadding * 2
        let size = NSSize(width: side, height: side)
        setContentSize(size)
        contentView?.frame = NSRect(origin: .zero, size: size)
    }
}
