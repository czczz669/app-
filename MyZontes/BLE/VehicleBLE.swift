// MyZontesClone/MyZontes/BLE/VehicleBLE.swift
// 蓝牙 PKE 层复刻骨架（复刻自 MyZontes.VehicleBLE / BluetoothKeyLocation）
// 状态机依据逆向符号还原：key_arrival_near / key_arrival_waiting_near / challenge_received / lock_state_received
import Foundation
import CoreBluetooth

@MainActor
final class VehicleBLE: NSObject, ObservableObject {
    static let shared = VehicleBLE()

    enum BLEState {
        case unknown, scanning, connecting, connected, authenticated, blocked
    }

    @Published var state: BLEState = .unknown
    @Published var keyProximity: KeyProximity = .unknown
    @Published var lockState: Int?

    enum KeyProximity {
        case unknown, waitingNear, near, away
    }

    private var central: CBCentralManager?
    private var peripheral: CBPeripheral?
    private let restoreID = "com.qaqwq.yifangriding.vehicle-central"

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil,
                                   options: [CBCentralManagerOptionRestoreIdentifierKey: restoreID])
    }

    func startScan() {
        guard central?.state == .poweredOn else { return }
        state = .scanning
        central?.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    func stopScan() {
        central?.stopScan()
    }
}

extension VehicleBLE: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn: startScan()
        default: state = .unknown
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        // 依据广播名/服务 UUID 匹配 Zontes 车辆（UUID 需实测确认）
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? ""
        guard name.contains("Zontes") || name.contains("ZT") else { return }

        self.peripheral = peripheral
        state = .connecting
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        state = .connected
        peripheral.delegate = self
        peripheral.discoverServices(nil)
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        state = .scanning
        startScan()
    }
}

extension VehicleBLE: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        for ch in service.characteristics ?? [] {
            // 订阅通知特征，接收锁状态/挑战值
            peripheral.setNotifyValue(true, for: ch)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value else { return }
        // TODO: 按实测协议解析帧
        // challenge_received -> 生成响应
        // lock_state_received -> 更新 lockState
        // key_arrival_near / key_arrival_waiting_near -> 更新 keyProximity
    }
}
