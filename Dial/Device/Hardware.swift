//
//  Hardware.swift
//  Dial
//
//  Created by KrLite on 2024/3/21.
//

import Foundation
import Defaults
import IOKit.hid
import IOBluetooth
import CoreBluetooth
import ApplicationServices

// #region agent log
private func agentLog(_ hypothesisId: String, _ location: String, _ message: String, _ data: [String: Any] = [:]) {
    let payload: [String: Any] = [
        "sessionId": "020752",
        "runId": "run5",
        "hypothesisId": hypothesisId,
        "location": location,
        "message": message,
        "data": data,
        "timestamp": Int(Date().timeIntervalSince1970 * 1000)
    ]
    guard JSONSerialization.isValidJSONObject(payload),
          let json = try? JSONSerialization.data(withJSONObject: payload),
          let line = String(data: json, encoding: .utf8) else { return }
    let path = "/Users/sometkip/Source/surface-dial/.cursor/debug-020752.log"
    let url = URL(fileURLWithPath: path)
    if FileManager.default.fileExists(atPath: path), let handle = try? FileHandle(forWritingTo: url) {
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data((line + "\n").utf8))
    } else {
        try? (line + "\n").write(to: url, atomically: true, encoding: .utf8)
    }
}

private func hidWCharString(_ pointer: UnsafeMutablePointer<wchar_t>?) -> String {
    guard let pointer else { return "" }
    return NSString(
        bytes: UnsafePointer(pointer),
        length: wcslen(pointer) * MemoryLayout<wchar_t>.stride,
        encoding: String.Encoding.utf32LittleEndian.rawValue
    ) as String? ?? ""
}

private func hidErrorString(_ device: OpaquePointer?) -> String {
    hidWCharString(UnsafeMutablePointer(mutating: hid_error(device)))
}

private func enumerateHIDDevices(vendorId: UInt16 = 0, productId: UInt16 = 0) -> [[String: Any]] {
    var devices: [[String: Any]] = []
    guard let head = hid_enumerate(vendorId, productId) else { return devices }
    var current: UnsafeMutablePointer<hid_device_info>? = head
    while let info = current {
        devices.append([
            "vendorId": String(format: "0x%04X", info.pointee.vendor_id),
            "productId": String(format: "0x%04X", info.pointee.product_id),
            "product": hidWCharString(info.pointee.product_string),
            "manufacturer": hidWCharString(info.pointee.manufacturer_string),
            "usagePage": info.pointee.usage_page,
            "usage": info.pointee.usage,
            "busType": info.pointee.bus_type.rawValue,
            "path": info.pointee.path.flatMap { String(cString: $0) } ?? ""
        ])
        current = info.pointee.next
    }
    hid_free_enumeration(head)
    return devices
}

private func enumerateIOKitHIDDevices() -> [[String: Any]] {
    let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
    IOHIDManagerSetDeviceMatching(manager, nil)
    IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
    defer { IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone)) }
    guard let deviceSet = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else { return [] }
    return deviceSet.map { device in
        let vendor = IOHIDDeviceGetProperty(device, kIOHIDVendorIDKey as CFString) as? Int ?? -1
        let product = IOHIDDeviceGetProperty(device, kIOHIDProductIDKey as CFString) as? Int ?? -1
        return [
            "vendorId": String(format: "0x%04X", vendor),
            "productId": String(format: "0x%04X", product),
            "product": IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString) as? String ?? "",
            "transport": IOHIDDeviceGetProperty(device, kIOHIDTransportKey as CFString) as? String ?? "",
            "manufacturer": IOHIDDeviceGetProperty(device, kIOHIDManufacturerKey as CFString) as? String ?? ""
        ]
    }
}

private func bluetoothDeviceSnapshot() -> [[String: Any]] {
    let paired = (IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice]) ?? []
    return paired.map { device in
        [
            "name": device.name ?? "",
            "address": device.addressString ?? "",
            "connected": device.isConnected()
        ]
    }
}

private func knownDialBluetoothLookup() -> [String: Any] {
    let address = "a0-4a-5e-d9-11-f1"
    guard let device = IOBluetoothDevice(addressString: address) else {
        return ["found": false, "address": address]
    }
    return [
        "found": true,
        "address": device.addressString ?? address,
        "name": device.name ?? "",
        "connected": device.isConnected(),
        "paired": device.isPaired()
    ]
}

private final class BLEProbe: NSObject, CBCentralManagerDelegate {
    private let done = DispatchSemaphore(value: 0)
    private var manager: CBCentralManager?
    private var snapshot: [String: Any] = ["state": -1, "timedOut": true]
    private var connected: [[String: Any]] = []
    private var discovered: [[String: Any]] = []
    private var finished = false

    func run() -> [String: Any] {
        let queue = DispatchQueue(label: "studio.nnn.Dial.ble-probe")
        queue.async {
            self.manager = CBCentralManager(
                delegate: self,
                queue: queue,
                options: [CBCentralManagerOptionShowPowerAlertKey: false]
            )
        }
        _ = done.wait(timeout: .now() + 4.5)
        return snapshot
    }

    private func finish(state: Int) {
        guard !finished else { return }
        finished = true
        manager?.stopScan()
        snapshot = [
            "state": state,
            "timedOut": false,
            "authorization": CBCentralManager.authorization.rawValue,
            "peripherals": connected,
            "discovered": discovered,
            "dial": (connected + discovered).filter {
                (($0["name"] as? String) ?? "").localizedCaseInsensitiveContains("dial")
            }
        ]
        done.signal()
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            let peripherals = central.retrieveConnectedPeripherals(withServices: [
                CBUUID(string: "1812"),
                CBUUID(string: "180A"),
                CBUUID(string: "180F")
            ])
            connected = peripherals.map { peripheral in
                [
                    "name": peripheral.name ?? "",
                    "id": peripheral.identifier.uuidString,
                    "state": peripheral.state.rawValue
                ]
            }
            central.scanForPeripherals(withServices: nil, options: nil)
            DispatchQueue.global().asyncAfter(deadline: .now() + 2.0) {
                self.finish(state: central.state.rawValue)
            }
        } else if central.state != .unknown && central.state != .resetting {
            finish(state: central.state.rawValue)
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? ""
        discovered.append([
            "name": peripheral.name ?? advertisedName,
            "id": peripheral.identifier.uuidString,
            "rssi": RSSI.intValue
        ])
    }
}

private func coreBluetoothSnapshot() -> [String: Any] {
    BLEProbe().run()
}

private final class DialBLEScanner: NSObject, CBCentralManagerDelegate {
    static let shared = DialBLEScanner()

    private var manager: CBCentralManager?
    private(set) var lastEvent: String = "idle"
    private(set) var lastAdvertisement: [String: Any] = [:]

    func start() {
        DispatchQueue.main.async {
            if self.manager == nil {
                self.manager = CBCentralManager(
                    delegate: self,
                    queue: .main,
                    options: [CBCentralManagerOptionShowPowerAlertKey: false]
                )
            } else {
                self.scanIfNeeded()
            }
        }
    }

    func snapshot() -> [String: Any] {
        [
            "event": lastEvent,
            "managerState": manager?.state.rawValue ?? -1,
            "advertisement": lastAdvertisement
        ]
    }

    private func scanIfNeeded() {
        guard let manager, manager.state == .poweredOn else { return }
        lastEvent = "scanning"
        manager.scanForPeripherals(withServices: [CBUUID(string: "1812")], options: nil)
        // #region agent log
        agentLog("L", "Hardware.swift:DialBLEScanner", "BLE scan started without connecting", snapshot())
        // #endregion
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        lastEvent = "managerState"
        // #region agent log
        agentLog("L", "Hardware.swift:DialBLEScanner", "BLE manager state", [
            "state": central.state.rawValue,
            "authorization": CBCentralManager.authorization.rawValue
        ])
        // #endregion
        scanIfNeeded()
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? ""
        let name = peripheral.name ?? advertisedName
        guard name.localizedCaseInsensitiveContains("Surface Dial") else { return }
        lastEvent = "discovered"
        lastAdvertisement = [
            "name": name,
            "id": peripheral.identifier.uuidString,
            "rssi": RSSI.intValue,
            "advertisedServices": (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []).map(\.uuidString),
            "peripheralState": peripheral.state.rawValue
        ]
        // #region agent log
        agentLog("L,M", "Hardware.swift:DialBLEScanner", "Surface Dial advertisement", lastAdvertisement)
        // #endregion
    }
}

private func dialBLESnapshot() -> [String: Any] {
    DialBLEScanner.shared.snapshot()
}
// #endregion

protocol InputHandler {
    func onButtonStateChanged(_ buttonState: Hardware.ButtonState)
    func onRotation(_ direction: Direction, _ buttonState: Hardware.ButtonState)
}

@Observable class Hardware {
    private struct ReadBuffer {
        let pointer: UnsafeMutablePointer<UInt8>
        let size: Int
        init(size: Int) {
            self.size = size
            pointer = UnsafeMutablePointer<UInt8>.allocate(capacity: size)
        }
    }
    
    // MARK: Product identifiers for Surface Dials
    static let vendorId: UInt16 = 0x045E
    static let productId: UInt16 = 0x091B
    
    var connectionStatus: ConnectionStatus = .disconnected
    var buttonState: ButtonState = .released
    var lastButtonState: ButtonState = .released
    var inputHandler: InputHandler?
    
    private var dev: OpaquePointer?
    private let readBuffer = ReadBuffer(size: 1024)
    private var thread: Thread?
    private var isRunning: Bool = false
    private let semaphore = DispatchSemaphore(value: 0)
    
    deinit {
        stop()
        hid_exit()
    }
}

extension Hardware {
    enum ConnectionStatus {
        case connected(String)
        
        case disconnected
        
        var isConnected: Bool {
            switch self {
            case .connected(_):
                true
            case .disconnected:
                false
            }
        }
    }
    
    enum HapticsMode: UInt8 {
        case none = 0x02
        
        case buzz = 0x03
        
        case continuous = 0x04
    }
    
    enum InputReport {
        case dial(ButtonState, Direction?)
        
        case unknown
        
        var debugMessage: String? {
            switch self {
            case .unknown:
                "(unknown)"
            default:
                nil
            }
        }
    }
    
    enum ButtonState {
        case pressed
        
        case released
    }
}

extension Hardware {
    var isConnected: Bool {
        dev != nil
    }
    
    var manufacturer: String {
        get {
            guard let dev = self.dev else {
                return ""
            }
            
            let buffer = UnsafeMutablePointer<wchar_t>.allocate(capacity: 255)
            hid_get_manufacturer_string(dev, buffer, 255)
            
            return NSString(wcharArray: buffer) as String
        }
    }
    
    var serialNumber: String {
        get {
            guard let dev = self.dev else {
                return ""
            }
            
            let buffer = UnsafeMutablePointer<wchar_t>.allocate(capacity: 255)
            hid_get_serial_number_string(dev, buffer, 255)
            
            return NSString(wcharArray: buffer) as String
        }
    }
    
    @discardableResult
    private func connect() -> Bool {
        // #region agent log
        let matching = enumerateHIDDevices(vendorId: Hardware.vendorId, productId: Hardware.productId)
        let allDevices = enumerateHIDDevices()
        agentLog("A,B,C", "Hardware.swift:connect", "HID enumerate before hid_open", [
            "matchingCount": matching.count,
            "matching": matching,
            "allCount": allDevices.count,
            "allDevices": allDevices,
            "listenAccess": IOHIDCheckAccess(kIOHIDRequestTypeListenEvent).rawValue,
            "postAccess": IOHIDCheckAccess(kIOHIDRequestTypePostEvent).rawValue
        ])
        // #endregion
        // #region agent log
        let iokitDevices = enumerateIOKitHIDDevices()
        let bluetoothDevices = bluetoothDeviceSnapshot()
        agentLog("F,G,H", "Hardware.swift:connect", "IOKit HID and IOBluetooth snapshot", [
            "iokitCount": iokitDevices.count,
            "iokitDevices": iokitDevices,
            "bluetoothCount": bluetoothDevices.count,
            "bluetoothDevices": bluetoothDevices,
            "dialBluetooth": bluetoothDevices.filter {
                (($0["name"] as? String) ?? "").localizedCaseInsensitiveContains("dial")
            }
        ])
        // #endregion
        // #region agent log
        let knownDial = knownDialBluetoothLookup()
        agentLog("I,J", "Hardware.swift:connect", "CoreBluetooth and known dial address", [
            "knownDial": knownDial
        ])
        // #endregion
        // #region agent log
        agentLog("L,M", "Hardware.swift:connect", "Dial BLE scanner snapshot", dialBLESnapshot())
        // #endregion
        dev = hid_open(Hardware.vendorId, Hardware.productId, nil)
        // #region agent log
        agentLog("A,B,C", "Hardware.swift:connect", "hid_open result", [
            "opened": isConnected,
            "hidError": hidErrorString(dev),
            "vendorId": String(format: "0x%04X", Hardware.vendorId),
            "productId": String(format: "0x%04X", Hardware.productId)
        ])
        // #endregion
        
        if isConnected {
            print("Connected to device \(serialNumber)!")
            
            connectionStatus = .connected(serialNumber)
            buzz(3)
            initSensitivity(autoTriggers: Defaults.currentController?.autoTriggers ?? false)
            // #region agent log
            agentLog("P,Q,R", "Hardware.swift:connect", "post-open runtime state", [
                "serialNumber": serialNumber,
                "axTrusted": AXIsProcessTrusted(),
                "listenAccess": IOHIDCheckAccess(kIOHIDRequestTypeListenEvent).rawValue,
                "postAccess": IOHIDCheckAccess(kIOHIDRequestTypePostEvent).rawValue,
                "currentController": Defaults.currentController?.name ?? "",
                "firstMatchUsagePage": matching.first?["usagePage"] ?? -1,
                "firstMatchUsage": matching.first?["usage"] ?? -1,
                "matchingCount": matching.count
            ])
            // #endregion
        }
        
        return isConnected
    }
    
    private func disconnect() {
        if let dev = self.dev {
            print("Device disconnected.")
            
            // TODO: EXC_BAD_ACCESS, why?
            //hid_close(dev)
            
            self.dev = nil
            connectionStatus = .disconnected
            initSensitivity(autoTriggers: false)
        }
    }
    
    // https://github.com/daniel5151/surface-dial-linux/blob/main/src/dial_device/haptics.rs
    func initSensitivity(autoTriggers haptics: Bool) {
        if isConnected {
            let autoTriggers = haptics && !MainController.instance.isAgent
            let steps_lo = 360 & 0xff
            let steps_hi = (360 >> 8) & 0xff
            var buf: Array<UInt8> = []
            
            buf.append(0x01) // Report ID
            buf.append(UInt8(steps_lo))
            buf.append(UInt8(steps_hi))
            buf.append(0x00) // Repeat count
            
            buf.append(autoTriggers ? 0x03 : 0x02) // Buzz style
            
            buf.append(0x00) // Waveform cutoff time
            buf.append(0x00) // Retrigger period (lo)
            buf.append(0x00) // Retrigger period (hi)
            
            hid_send_feature_report(dev, buf, 8)
        }
    }
    
    func buzz(_ repeatCount: UInt8 = 1) {
        guard repeatCount > 0 else { return }
        
        if Defaults[.globalHapticsEnabled] && isConnected {
            var buf: Array<UInt8> = []
            
            buf.append(0x01) // Report ID
            buf.append(repeatCount - 1) // Repeat count
            
            buf.append(HapticsMode.buzz.rawValue) // Buzz
            
            buf.append(0x00) // Retrigger period (lo)
            buf.append(0x00) // Retrigger period (hi)
            
            hid_write(dev, buf, 5)
        }
    }
    
    private func parse(_ bytes: UnsafeMutableBufferPointer<UInt8>) -> InputReport {
        switch bytes[0] {
        case 0x01 where bytes.count >= 4:
            let buttonState = bytes[1] & 0x01 == 0x01 ? ButtonState.pressed : .released
            let hasRotation = bytes[2] != 0x00
            var direction: Direction?
            
            if hasRotation {
                direction = switch bytes[3] {
                case 0x00:
                        .clockwise
                case 0xff:
                        .counterclockwise
                default:
                    nil
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) { // Hack
                self.buttonState = buttonState
            }
            
            return .dial(buttonState, direction?.multiply(Defaults[.globalDirection]))
        default:
            return .unknown
        }
    }
    
    func read() -> InputReport? {
        guard let dev = self.dev else { return nil }
        
        let readBytes = hid_read(dev, readBuffer.pointer, readBuffer.size)
        
        if readBytes <= 0 {
            // #region agent log
            agentLog("E", "Hardware.swift:read", "hid_read failed, disconnecting", [
                "readBytes": readBytes,
                "hidError": hidErrorString(dev)
            ])
            // #endregion
            disconnect()
            return nil
        }
        
        let array = UnsafeMutableBufferPointer(start: readBuffer.pointer, count: Int(readBytes))
        let dataStr = array.map({ String(format:"%02X", $0)}).joined(separator: " ")
        
        let result = parse(array)
        print("Reading data from device: \(dataStr)", result.debugMessage ?? "")
        // #region agent log
        agentLog("N,O", "Hardware.swift:read", "hid_read report", [
            "readBytes": readBytes,
            "hex": dataStr,
            "reportId": array.first ?? 0,
            "parsed": String(describing: result),
            "axTrusted": AXIsProcessTrusted()
        ])
        // #endregion
        
        return result
    }
}

extension Hardware {
    func start() {
        // #region agent log
        let initResult = hid_init()
        agentLog("C", "Hardware.swift:start", "Hardware.start hid_init", [
            "hidInit": initResult,
            "listenAccess": IOHIDCheckAccess(kIOHIDRequestTypeListenEvent).rawValue,
            "postAccess": IOHIDCheckAccess(kIOHIDRequestTypePostEvent).rawValue
        ])
        // #endregion
        DialBLEScanner.shared.start()
        self.thread = Thread(
            target: self,
            selector: #selector(threadProc(_:)),
            object: nil
        );
        
        isRunning = true;
        thread!.start()
    }
    
    func stop() {
        isRunning = false
        
        if let thread {
            semaphore.signal()
            disconnect()
            
            while !thread.isFinished {}
            self.thread = nil
        }
    }
    
    @objc
    private func threadProc(_ arg: NSObject) {
        while isRunning {
            if !isConnected {
                print("Connecting to device...")
                
                if !connect() {
                    print("Connection failed.")
                    // #region agent log
                    agentLog("D", "Hardware.swift:threadProc", "connect failed, will wait 60s", [
                        "isRunning": isRunning
                    ])
                    // #endregion
                }
            }
            
            while isConnected {
                switch read() {
                case .dial(let buttonState, let direction):
                    switch buttonState {
                    case .pressed where lastButtonState == .released:
                        inputHandler?.onButtonStateChanged(.pressed)
                    case .released where lastButtonState == .pressed:
                        inputHandler?.onButtonStateChanged(.released)
                    default:
                        break
                    }
                    
                    if let direction {
                        inputHandler?.onRotation(direction, buttonState)
                    }
                    // #region agent log
                    agentLog("P,R", "Hardware.swift:threadProc", "handled dial input", [
                        "buttonPressed": buttonState == .pressed,
                        "hasDirection": direction != nil,
                        "controller": Defaults.currentController?.name ?? "",
                        "axTrusted": AXIsProcessTrusted()
                    ])
                    // #endregion
                    
                    self.lastButtonState = buttonState
                default:
                    break
                }
            }
            
            print("Waiting for 1 second before next try.")
            // #region agent log
            agentLog("D", "Hardware.swift:threadProc", "retry wait interval", [
                "retrySeconds": 1
            ])
            // #endregion
            let _ = semaphore.wait(timeout: .now().advanced(by: .seconds(1)))
        }
    }
}

extension Hardware {
    var callback: Callback {
        Callback(self)
    }
    
    struct Callback {
        private var hardware: Hardware
        
        init(_ device: Hardware) {
            self.hardware = device
        }
        
        func buzz(_ repeatCount: UInt8 = 1) {
            hardware.buzz(repeatCount)
        }
        
        func initSensitivity(autoTriggers haptics: Bool) {
            hardware.initSensitivity(autoTriggers: haptics)
        }
    }
}

