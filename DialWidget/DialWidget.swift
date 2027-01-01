//
//  DialWidget.swift
//  DialWidget
//

import SwiftUI
import WidgetKit

struct DialStatusEntry: TimelineEntry {
    let date: Date
    let snapshot: DialStatusSnapshot
}

struct DialStatusProvider: TimelineProvider {
    func placeholder(in context: Context) -> DialStatusEntry {
        DialStatusEntry(
            date: .now,
            snapshot: DialStatusSnapshot(
                isConnected: true,
                serialNumber: nil,
                batteryPercent: 100,
                updatedAt: .now
            )
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (DialStatusEntry) -> Void) {
        completion(DialStatusEntry(date: .now, snapshot: DialStatusStore.load()))
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<DialStatusEntry>) -> Void) {
        let entry = DialStatusEntry(date: .now, snapshot: DialStatusStore.load())
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now.addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct DialStatusWidgetView: View {
    var entry: DialStatusEntry
    
    var body: some View {
        VStack(spacing: 8) {
            Image("Model")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 72)
                .opacity(entry.snapshot.isConnected ? 1 : 0.35)
            
            Text("Surface Dial")
                .font(.headline)
            
            if entry.snapshot.isConnected {
                Text(batteryText)
                    .font(.title2.monospacedDigit())
            } else {
                Text("Disconnected")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(.fill.tertiary, for: .widget)
    }
    
    private var batteryText: String {
        if let batteryPercent = entry.snapshot.batteryPercent {
            "\(batteryPercent)%"
        } else {
            "Battery unavailable"
        }
    }
}

struct DialStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: DialStatusStore.widgetKind, provider: DialStatusProvider()) { entry in
            DialStatusWidgetView(entry: entry)
        }
        .configurationDisplayName("Surface Dial")
        .description("Shows the Surface Dial connection and battery level.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct DialWidgetBundle: WidgetBundle {
    var body: some Widget {
        DialStatusWidget()
    }
}
