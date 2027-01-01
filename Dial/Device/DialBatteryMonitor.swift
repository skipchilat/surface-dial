//
//  DialBatteryMonitor.swift
//  Dial
//

import Foundation
import CoreBluetooth
import WidgetKit

@Observable
final class DialBatteryMonitor: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    static let shared = DialBatteryMonitor()
    
    static let peripheralIdentifier = UUID(uuidString: "2A234D2C-0B76-4836-7859-E428642A01F9")!
    
    private let batteryService = CBUUID(string: "180F")
    private let batteryLevel = CBUUID(string: "2A19")
    
    var batteryPercent: Int?
    
    private var central: CBCentralManager?
    private var peripheral: CBPeripheral?
    private var refreshTimer: Timer?
    private var retryWorkItem: DispatchWorkItem?
    private var isReading = false
    
    private override init() {
        super.init()
    }
    
    func start() {
        if central == nil {
            central = CBCentralManager(delegate: self, queue: .main)
        }
        
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        
        Task { @MainActor in
            for await _ in observationTrackingStream({ dial.hardware.connectionStatus }) {
                self.refresh()
            }
        }
        
        refresh()
    }
    
    func refresh() {
        publishSnapshot()
        
        guard dial.hardware.connectionStatus.isConnected else {
            batteryPercent = nil
            stopPeripheralSession()
            publishSnapshot()
            return
        }
        
        guard let central, central.state == .poweredOn else { return }
        guard !isReading else { return }
        
        isReading = true
        let known = central.retrievePeripherals(withIdentifiers: [Self.peripheralIdentifier])
        guard let peripheral = known.first else {
            isReading = false
            scheduleRetry()
            return
        }
        
        self.peripheral = peripheral
        peripheral.delegate = self
        
        if peripheral.state == .connected {
            peripheral.discoverServices([batteryService])
        } else {
            central.connect(peripheral, options: nil)
        }
    }
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            refresh()
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([batteryService])
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        isReading = false
        scheduleRetry()
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        isReading = false
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard error == nil, let service = peripheral.services?.first(where: { $0.uuid == batteryService }) else {
            finishRead()
            return
        }
        
        peripheral.discoverCharacteristics([batteryLevel], for: service)
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard error == nil, let characteristic = service.characteristics?.first(where: { $0.uuid == batteryLevel }) else {
            finishRead()
            return
        }
        
        peripheral.readValue(for: characteristic)
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        if error == nil, let value = characteristic.value?.first {
            batteryPercent = Int(value)
        }
        
        finishRead()
    }
    
    private func scheduleRetry() {
        retryWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.refresh()
        }
        retryWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
    }
    
    private func finishRead() {
        isReading = false
        publishSnapshot()
        stopPeripheralSession()
        if batteryPercent == nil, dial.hardware.connectionStatus.isConnected {
            scheduleRetry()
        }
    }
    
    private func stopPeripheralSession() {
        if let peripheral, peripheral.state == .connected || peripheral.state == .connecting {
            central?.cancelPeripheralConnection(peripheral)
        }
        peripheral = nil
    }
    
    private func publishSnapshot() {
        let connectionStatus = dial.hardware.connectionStatus
        let serial: String?
        switch connectionStatus {
        case .connected(let value):
            serial = value
        case .disconnected:
            serial = nil
        }
        
        DialStatusStore.save(
            DialStatusSnapshot(
                isConnected: connectionStatus.isConnected,
                serialNumber: serial,
                batteryPercent: connectionStatus.isConnected ? batteryPercent : nil,
                updatedAt: .now
            )
        )
        WidgetCenter.shared.reloadTimelines(ofKind: DialStatusStore.widgetKind)
    }
}
