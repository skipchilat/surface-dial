//
//  DialMenuSettingsView.swift
//  Dial
//
//  Created by KrLite on 2024/3/20.
//

import SwiftUI
import Defaults

struct DialMenuSettingsView: View {
    @Default(.dialMenuThickness) private var thickness
    @Default(.dialMenuAnimation) private var animation
    @Default(.dialMenuAppearsAtCursor) private var appearsAtCursor
    
    @State private var previewModel = DialMenuModel()
    
    var body: some View {
        VStack(spacing: 0) {
            DialMenuView(model: previewModel, isPreview: true)
                .padding(.vertical, 24)
            
            Form {
                Section("Appearance") {
                    Picker("Thickness", selection: $thickness) {
                        ForEach(DialMenuThickness.allCases) { thickness in
                            Text(thickness.name)
                        }
                    }
                    
                    Picker("Animation", selection: $animation) {
                        ForEach(DialMenuAnimation.allCases) { animation in
                            Text(animation.name)
                        }
                    }
                }
                
                Section("Placement") {
                    Toggle(isOn: $appearsAtCursor) {
                        Text("Appears at cursor")
                        
                        Text("Places the dial menu at the pointer. When off, the menu is centered on the screen that contains the pointer.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
        }
    }
}

#Preview {
    DialMenuSettingsView()
        .frame(width: 760)
}
