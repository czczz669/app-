// MyZontesClone/MyZontes/Projection/EasyConnDiscovery.swift
// 投屏设备发现（复刻自 DaxianPlay 的 EasyConnDiscovery）
// Bonjour 服务：_carplay-ctrl._tcp / _EasyConn._tcp / _tds-carkit._tcp / _airplay._tcp
import Foundation
import Network

/// mDNS 投屏设备发现
final class EasyConnDiscovery: NSObject, ObservableObject {
    @Published private(set) var discoveredDevices: [ProjectionDevice] = []

    private var browser: NWBrowser?
    private let services = [
        "_carplay-ctrl._tcp",
        "_EasyConn._tcp",
        "_tds-carkit._tcp",
        "_airplay._tcp"
    ]

    struct ProjectionDevice: Identifiable {
        let id = UUID()
        let name: String
        let type: String
        let host: String
        let port: UInt16
    }

    func start() {
        let params = NWParameters()
        params.includePeerToPeer = true

        browser = NWBrowser(for: .bonjour(type: "_carplay-ctrl._tcp", domain: nil), using: params)
        browser?.browseResultsChangedHandler = { [weak self] results, _ in
            self?.handle(results)
        }
        browser?.start(queue: .main)
    }

    func stop() {
        browser?.cancel()
        browser = nil
    }

    private func handle(_ results: Set<NWBrowser.Result>) {
        var devices: [ProjectionDevice] = []
        for result in results {
            switch result.endpoint {
            case .service(let name, let type, let domain, _):
                devices.append(ProjectionDevice(
                    name: name,
                    type: type,
                    host: "\(name).\(type).\(domain)",
                    port: 0
                ))
            default:
                break
            }
        }
        discoveredDevices = devices
    }
}
