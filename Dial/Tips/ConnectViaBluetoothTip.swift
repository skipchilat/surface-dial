//
//  ConnectViaBluetoothTip.swift
//  Dial
//
//  Created by KrLite on 2024/3/22.
//

import Foundation
import SwiftUI
import TipKit

struct ConnectViaBluetoothTip: Tip {
    static let didConnect = Tips.Event(id: "connectViaBluetoothDidConnect")
    
    var title: Text {
        Text("Connect via Bluetooth")
    }
    
    var message: Text? {
        Text("Discover and connect to your device in Settings app so that \(Bundle.main.appName) is able to take charge of it. Click the reconnect button when your device is ready.")
    }
    
    var image: Image? {
        Image(systemSymbol: .antennaRadiowavesLeftAndRight)
    }
    
    var actions: [Action] {
        [
            .init(perform: openBluetoothSettings) {
                Text("Open in Settings")
            }
        ]
    }
    
    var rules: [Rule] {
        [
            #Rule(ConnectViaBluetoothTip.didConnect) {
                $0.donations.count < 1
            },
        ]
    }
    
    func openBluetoothSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings") else {
            return
        }
        
        NSWorkspace.shared.open(url)
    }
}

/// Keeps the Bluetooth popover inside the 450pt General settings window.
struct ConnectViaBluetoothTipStyle: TipViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                configuration.image?
                    .symbolRenderingMode(.hierarchical)
                    .font(.title)
                    .foregroundStyle(.green)
                
                VStack(alignment: .leading, spacing: 4) {
                    configuration.title?
                        .font(.headline)
                    
                    configuration.message?
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    configuration.tip.invalidate(reason: .tipClosed)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            
            ForEach(configuration.actions) { action in
                Button(action: action.handler) {
                    action.label()
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(12)
        .frame(width: 280)
    }
}
