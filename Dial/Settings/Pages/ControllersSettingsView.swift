//
//  ControllersSettingsView.swift
//  Dial
//
//  Created by KrLite on 2024/3/20.
//

import SwiftUI
import Defaults

struct ControllersSettingsView: View {
    // Do not use `@Default()` as it results in data inconsistencies and index out of range errors.
    @State var activated: [ControllerID] = []
    @State var inactivated: [ControllerID] = []
    @State var selected: ControllerID?
    
    @State var searchText: String = ""
    
    func filter(_ data: Binding<[ControllerID]>) -> Array<Binding<ControllerID>> {
        data.filter {
            searchText.isEmpty || ($0.wrappedValue.controller.name ?? "").localizedStandardContains(searchText)
        }
    }
    
    func binding(for id: ControllerID) -> Binding<ControllerID>? {
        if let index = activated.firstIndex(of: id) {
            return $activated[index]
        }
        if let index = inactivated.firstIndex(of: id) {
            return $inactivated[index]
        }
        return nil
    }
    
    func deleteControllers(at offsets: IndexSet, from data: Binding<[ControllerID]>) {
        let ids = offsets.map { filter(data)[$0].wrappedValue }
        for id in ids {
            Defaults.removeController(id: id)
            if selected == id {
                selected = nil
            }
        }
    }
    
    func moveControllers(from offsets: IndexSet, to destination: Int, in data: Binding<[ControllerID]>) {
        let visible = filter(data).map(\.wrappedValue)
        let moving = offsets.map { visible[$0] }
        var items = data.wrappedValue
        items.removeAll { moving.contains($0) }
        
        var visibleDestination = destination
        while visibleDestination < visible.count, moving.contains(visible[visibleDestination]) {
            visibleDestination += 1
        }
        
        let insertIndex: Int
        if visibleDestination < visible.count, let index = items.firstIndex(of: visible[visibleDestination]) {
            insertIndex = index
        } else {
            insertIndex = items.count
        }
        
        items.insert(contentsOf: moving, at: insertIndex)
        data.wrappedValue = items
    }
    
    @ViewBuilder
    func buildListView() -> some View {
        List(selection: $selected) {
            Section("Activated") {
                ForEach(filter($activated)) { id in
                    ControllerStateEntryView(id: id)
                        .tag(id.wrappedValue)
                }
                .onDelete { indexSet in
                    deleteControllers(at: indexSet, from: $activated)
                }
                .onMove { indexSet, destination in
                    moveControllers(from: indexSet, to: destination, in: $activated)
                    Defaults[.activatedControllerIDs] = activated
                    selected = nil
                }
            }
            
            Section("Inactivated") {
                ForEach(filter($inactivated)) { id in
                    ControllerStateEntryView(id: id)
                        .tag(id.wrappedValue)
                }
                .onDelete { indexSet in
                    deleteControllers(at: indexSet, from: $inactivated)
                }
                .onMove { indexSet, destination in
                    moveControllers(from: indexSet, to: destination, in: $inactivated)
                    Defaults[.inactivatedControllerIDs] = inactivated
                    selected = nil
                }
            }
        }
        .listStyle(.inset)
    }
    
    @ViewBuilder
    func buildFooterView() -> some View {
        HStack {
            Text("\($activated.count + $inactivated.count) controllers, \($activated.count) activated")
                .font(.footnote)
                .foregroundStyle(.placeholder)
            
            Spacer()
            
            Button {
                guard let selected else { return }
                Defaults.removeController(id: selected)
                
                self.selected = nil
            } label: {
                Image(systemSymbol: .minus)
            }
            .disabled(selected == nil)
            
            Menu {
                Menu {
                    ForEach(ControllerID.Builtin.availableCases) { id in
                        Button {
                            Defaults.appendBuiltinController(id: id)
                        } label: {
                            Text(id.controller.name ?? controllerNamePlaceholder)
                            id.controller.symbol.image
                        }
                        .disabled(activated.contains(id.linkage) || inactivated.contains(id.linkage))
                    }
                } label: {
                    Text("Builtin")
                    Image(systemSymbol: .ellipsisCurlybraces)
                }
                
                Button {
                    Defaults.appendNewController()
                } label: {
                    Text(controllerNamePlaceholder)
                    Image(systemSymbol: .gearBadge)
                }
            } label: {
                Image(systemSymbol: .plus)
            }
        }
        .buttonStyle(.borderless)
    }
    
    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                TextField("Search", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                buildListView()
                    .animation(.easeInOut, value: activated)
                    .animation(.easeInOut, value: inactivated)
                
                Divider()
                
                buildFooterView()
                    .padding(.horizontal)
                    .padding(.vertical, 8)
            }
            .frame(minWidth: 250, idealWidth: 280, maxWidth: 340)
            
            Group {
                if let selected, let id = binding(for: selected) {
                    ShortcutsControllerDetailsView(id: id)
                } else {
                    StaleView()
                        .frame(width: 64)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(minWidth: 420)
        }
        .task {
            // MARK: Update activated controller ids
            
            for await activatedControllerIDs in Defaults.updates(.activatedControllerIDs) {
                // Clear the list to force refresh it, important!
                self.activated = []
                self.activated = activatedControllerIDs
            }
        }
        .task {
            // MARK: Update inactivated controller ids
            
            for await inactivatedControllerIDs in Defaults.updates(.inactivatedControllerIDs) {
                // Clear the list to force refresh it, important!
                self.inactivated = []
                self.inactivated = inactivatedControllerIDs
            }
        }
    }
}

#Preview {
    ControllersSettingsView()
        .frame(width: 760, height: 560)
}
