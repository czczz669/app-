// MyZontesClone/MyZontes/Projection/ProjectionProtocol.swift
// 投屏协议层（复刻自 DaxianPlay/TDSCarKit 的 ProjectionProtocol + SessionState）
// RTSP 风格：OPTIONS / GET / POST / SETUP / RECORD / TEARDOWN
import Foundation

// MARK: - 协议方法

enum ProjectionMethod: String {
    case options = "OPTIONS"
    case get = "GET"
    case post = "POST"
    case setup = "SETUP"
    case record = "RECORD"
    case teardown = "TEARDOWN"
}

// MARK: - 会话状态机（复刻 SessionState / SessionError）

enum ProjectionSessionState {
    case idle
    case setup           // SETUP 已发送，等待确认
    case recording       // RECORD 进行中，媒体流传输
    case teardown        // TEARDOWN 拆除中
    case failed(ProjectionSessionError)
}

enum ProjectionSessionError: Error {
    case eofAtRecordBoundary      // record 边界 EOF，等待新 SETUP
    case eofInsideRecord          // record 内部 EOF
    case tcpError(String)         // TCP 错误
    case rejectedRecord           // 被拒绝的 record
    case retiredStreamID          // 退休的流 ID
    case streamIDHistoryFull      // 流 ID 历史满
    case retiredChannel           // 退休通道，需新验证控制会话
}

// MARK: - 投屏会话（复刻 CarPlayMediaSession）

final class ProjectionSession {
    private(set) var state: ProjectionSessionState = .idle
    private(set) var streamID: UInt32 = 0
    private(set) var sequence: UInt32 = 0

    var onStateChange: ((ProjectionSessionState) -> Void)?

    /// 收到 SETUP 请求
    func handleSetup() {
        state = .setup
        streamID += 1
        onStateChange?(state)
    }

    /// 收到 RECORD（媒体数据传输）
    func handleRecord() {
        guard case .setup = state else {
            state = .failed(.rejectedRecord)
            onStateChange?(state)
            return
        }
        state = .recording
        onStateChange?(state)
    }

    /// TEARDOWN
    func handleTeardown() {
        state = .teardown
        onStateChange?(state)
    }

    /// 新视频 SETUP（旧流 ID 退休）
    func retireStream() {
        state = .failed(.retiredStreamID)
        onStateChange?(state)
    }
}

// MARK: - IAP2 数据包（复刻 IAP2Packet）

struct IAP2Packet {
    let control: UInt8
    let sequence: UInt8
    let acknowledgement: UInt8
    let session: UInt8
    let payload: Data

    /// 序列化为 IAP2 帧
    var bytes: Data {
        var d = Data()
        d.append(control)
        d.append(sequence)
        d.append(acknowledgement)
        d.append(session)
        d.append(payload)
        return d
    }

    /// 从字节流解析 IAP2 帧
    static func parse(_ data: Data) -> IAP2Packet? {
        guard data.count >= 4 else { return nil }
        return IAP2Packet(
            control: data[data.startIndex],
            sequence: data[data.startIndex + 1],
            acknowledgement: data[data.startIndex + 2],
            session: data[data.startIndex + 3],
            payload: data.subdata(in: (data.startIndex + 4)..<data.endIndex)
        )
    }
}
