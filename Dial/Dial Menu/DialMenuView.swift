//
//  DialMenuView.swift
//  Dial
//
//  Created by KrLite on 2024/3/31.
//

import SwiftUI
import Defaults
import SFSafeSymbols

enum DialMenuIconDirection {
    case upper
    case lower
}

@Observable
final class DialMenuModel {
    var showDetails = true
    var radiansOffset: Double = 0
    var iconDirection: DialMenuIconDirection = .upper
    var isPressed = false
}

struct DialMenuView: View {
    static let innerDiameter: CGFloat = 220
    static let shadowPadding: CGFloat = 24
    
    var model: DialMenuModel
    var isPreview: Bool = false
    
    @Default(.currentControllerID) private var currentControllerID
    @Default(.activatedControllerIDs) private var activatedControllerIDs
    @Default(.dialMenuThickness) private var thickness
    @Default(.dialMenuAnimation) private var animation
    
    private var outerDiameter: CGFloat {
        Self.innerDiameter + thickness.value * 2
    }
    
    private var ringRadius: CGFloat {
        (Self.innerDiameter + outerDiameter) / 4
    }
    
    private var currentIndex: Int {
        guard let currentControllerID else { return 0 }
        return activatedControllerIDs.firstIndex(of: currentControllerID) ?? 0
    }
    
    private var ringRotation: Double {
        let count = max(activatedControllerIDs.count, 1)
        return Double(currentIndex) / Double(count) * 360 + model.radiansOffset * 180 / .pi
    }
    
    private var currentController: Controller? {
        currentControllerID?.controller ?? activatedControllerIDs.first?.controller
    }
    
    var body: some View {
        ZStack {
            VisualEffectView(material: .menu, blendingMode: .behindWindow, masksToCircle: true)
                .opacity(model.showDetails ? 1 : 0.35)
            
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow, masksToCircle: true)
                .padding(thickness.value * 0.15)
                .opacity(model.showDetails ? 1 : 0.35)
            
            VisualEffectView(material: .contentBackground, blendingMode: .behindWindow, masksToCircle: true)
                .frame(width: Self.innerDiameter, height: Self.innerDiameter)
            
            iconRing
                .opacity(model.showDetails ? 1 : 0)
            
            centerContent
        }
        .frame(width: outerDiameter, height: outerDiameter)
        .shadow(radius: isPreview ? 6 : 10)
        .scaleEffect(isPreview ? 1 : (model.isPressed ? 0.9 : 1))
        .padding(Self.shadowPadding)
        .animation(isPreview ? nil : .easeInOut(duration: 0.1), value: model.isPressed)
        .animation(isPreview ? nil : animation.value, value: currentControllerID)
        .animation(isPreview ? nil : animation.value, value: model.radiansOffset)
        .animation(isPreview ? nil : .easeInOut(duration: 0.15), value: model.showDetails)
    }
    
    private var iconRing: some View {
        ZStack {
            ForEach(Array(activatedControllerIDs.enumerated()), id: \.offset) { index, id in
                let count = max(activatedControllerIDs.count, 1)
                let angle = Double(index) / Double(count) * 360
                let isCurrent = index == currentIndex
                
                id.controller.symbol.image
                    .font(.system(size: thickness.value * 0.55, weight: .regular))
                    .foregroundStyle(isCurrent ? Color.accentColor : Color.secondary)
                    .opacity(isCurrent ? 1 : 0.8)
                    .offset(y: -ringRadius)
                    .rotationEffect(.degrees(angle))
            }
        }
        .rotationEffect(.degrees(-ringRotation))
    }
    
    private var centerContent: some View {
        VStack(spacing: 10) {
            if model.iconDirection == .lower {
                titleText
            }
            
            if !model.showDetails, let symbol = currentController?.symbol {
                symbol.image
                    .font(.system(size: Self.innerDiameter * 0.135, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
            
            if model.iconDirection == .upper {
                titleText
            }
        }
        .offset(y: model.showDetails ? 0 : (model.iconDirection == .upper ? -Self.innerDiameter / 8 : Self.innerDiameter / 8))
    }
    
    private var titleText: some View {
        Text(currentController?.name ?? controllerNamePlaceholder)
            .font(.system(size: Self.innerDiameter * 0.0875, weight: .medium))
            .foregroundStyle(model.showDetails ? Color.accentColor : Color.primary)
            .multilineTextAlignment(.center)
            .frame(width: Self.innerDiameter - 24)
    }
}

#Preview {
    DialMenuView(model: DialMenuModel(), isPreview: true)
        .padding(40)
}
