// MyZontesClone/MyZontes/Projection/ProjectionManager.swift
// 投屏管理器（替换原 ZontesProjectionKit 的统一入口）
// 整合：传输(DirectAccessoryTransport) + 会话(ProjectionSession) + 渲染(H264Surface) + 发现(EasyConnDiscovery)
import Foundation

@MainActor
final class ProjectionManager: ObservableObject {
    static let shared = ProjectionManager()

    enum ProjectionStatus {
        case disconnected
        case discovering
        case connecting
        case setup
        case projecting
        case teardown
    }

    @Published private(set) var status: ProjectionStatus = .disconnected
    @Published private(set) var currentDevice: EasyConnDiscovery.ProjectionDevice?

    private let transport = DirectAccessoryTransport()
    private let session = ProjectionSession()
    private let surface = H264Surface()
    let discovery = EasyConnDiscovery()

    init() {
        session.onStateChange = { [weak self] state in
            Task { @MainActor in
                self?.mapState(state)
            }
        }
        transport.onData = { [weak self] data in
            self?.handleIncoming(data)
        }
    }

    /// 开始发现投屏设备
    func startDiscovery() {
        status = .discovering
        discovery.start()
    }

    /// 连接指定设备并启动投屏
    func connect(_ device: EasyConnDiscovery.ProjectionDevice) {
        currentDevice = device
        status = .connecting
        do {
            try transport.start(identifier: device.host, transportType: "CarPlay")
            session.handleSetup()
            status = .setup
        } catch {
            status = .disconnected
        }
    }

    /// 停止投屏
    func stop() {
        session.handleTeardown()
        transport.stop()
        discovery.stop()
        status = .teardown
    }

    // MARK: - 内部

    private func mapState(_ state: ProjectionSessionState) {
        switch state {
        case .idle: status = .disconnected
        case .setup: status = .setup
        case .recording: status = .projecting
        case .teardown: status = .teardown
        case .failed: status = .disconnected
        }
    }

    private func handleIncoming(_ data: Data) {
        // 1. 尝试解析 IAP2 数据包
        if let packet = IAP2Packet.parse(data) {
            // 会话/控制帧 → 投屏协议处理
            routePacket(packet)
        } else {
            // 2. 视频帧 → H264 渲染
            surface.decode(data, keyframe: false)
        }
    }

    private func routePacket(_ packet: IAP2Packet) {
        // 依据 payload 内容路由到 SETUP/RECORD/TEARDOWN 处理
        let text = String(data: packet.payload, encoding: .utf8) ?? ""
        if text.contains("SETUP") { session.handleSetup() }
        else if text.contains("RECORD") { session.handleRecord() }
        else if text.contains("TEARDOWN") { session.handleTeardown() }
    }
}
