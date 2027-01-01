//
//  ShortcutsControllerDetailsView.swift
//  Dial
//
//  Created by KrLite on 2024/3/29.
//

import SwiftUI

struct ShortcutsControllerDetailsView: View {
    @Binding var id: ControllerID
    
    @ViewBuilder
    func buildHeaderRow() -> some View {
        HStack {
            ControllerIconView(id: $id)
                .imageScale(.large)
                .frame(width: 32, height: 24)
            
            if id.isBuiltin {
                Text(id.controller.nameOrEmpty)
                    .font(.title3)
            } else {
                TextField(controllerNamePlaceholder, text: $id.controller.nameOrEmpty)
                    .textFieldStyle(.plain)
                    .controlSize(.large)
                    .font(.title3)
            }
            
            Spacer()
        }
    }
    
    @ViewBuilder
    func buildShortcutsView() -> some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    buildHeaderRow()
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fixedSize(horizontal: false, vertical: true)
            
            ShortcutsControllerConfigurationsView(id: $id)
        }
    }
    
    @ViewBuilder
    func buildBuiltinView() -> some View {
        Form {
            Section {
                buildHeaderRow()
            }
            
            if let controller = id.controller as? BuiltinController {
                Section {
                    BuiltinControllerDescriptionView(description: controller.controllerDescription)
                }
            }
            
            Section {
                Text("This controller is builtin, customizations are not applicable.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
    
    var body: some View {
        buildBuiltinView()
            .orSomeView(condition: !id.isBuiltin, buildShortcutsView)
    }
}

#Preview("Builtin") {
    ShortcutsControllerDetailsView(id: .constant(.builtin(.scroll)))
        .frame(width: 480, height: 560)
}

#Preview("Shortcuts") {
    ShortcutsControllerDetailsView(id: .constant(.shortcuts(.init())))
        .frame(width: 480, height: 560)
}
