// MyZontesClone/MyZontes/Projection/DirectAccessoryTransport.swift
// 附件传输层（复刻自 DaxianPlay 的 DirectAccessoryTransport.m）
// 原版基于 CoreAccessories ACCTransportClient（CarPlay 附件协议，私有 API）
// 私有 API 通过运行时反射访问，编译无需私有头
import Foundation

/// CarPlay 附件直连传输
final class DirectAccessoryTransport {
    private var client: AnyObject?          // ACCTransportClient 实例
    private var connection: AnyObject?      // ACCTransportClientConnection
    private var endpoint: AnyObject?        // ACCTransportClientEndpoint
    private var generation: UInt32 = 0

    var onData: ((Data) -> Void)?
    private var didReceiveData: ((Data) -> Void)?

    /// 启动附件传输（identifier: 附件标识，transportType: 传输类型）
    func start(identifier: String, transportType: String) throws {
        // 私有框架 CoreAccessories
        guard let cls = NSClassFromString("ACCTransportClient") as? NSObject.Type else {
            throw ProjectionSessionError.tcpError("CoreAccessories ACCTransportClient unavailable")
        }
        let client = cls.init()
        self.client = client

        // 反射调用 startConnectionWithType:andIdentifier:
        let sel = NSSelectorFromString("startConnectionWithType:andIdentifier:")
        if client.responds(to: sel) {
            // 运行时动态调用（私有 API）
            _ = client.perform(sel, with: transportType, with: identifier)
        }
    }

    /// 发送数据
    func send(_ data: Data) throws {
        guard let endpoint = endpoint else {
            throw ProjectionSessionError.tcpError("no endpoint")
        }
        let sel = NSSelectorFromString("sendData:forEndpoint:error:")
        if (endpoint as AnyObject).responds(to: sel) {
            // 运行时动态发送
            _ = (endpoint as AnyObject).perform(sel, with: data)
        }
    }

    /// 停止
    func stop() {
        guard let client = client else { return }
        let sel = NSSelectorFromString("stop")
        if client.responds(to: sel) {
            _ = client.perform(sel)
        }
        self.client = nil
        self.connection = nil
        self.endpoint = nil
    }

    /// 接收回调入口（由附件数据回调触发）
    func didReceive(_ data: Data) {
        generation += 1
        onData?(data)
    }
}
