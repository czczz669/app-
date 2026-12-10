// MyZontesClone/MyZontes/Models/ControlModel.swift
// 控制模型（复刻自 MyZontes 控制架构：ControlAction/ControlOutcome/ControlLogEntry）
import Foundation

// 控制通道：蓝牙为主，网络恢复
enum ControlChannel: String {
    case bluetooth
    case network
}

// 控制动作（还原自二进制：unlock/lock/seat/seatDoublePress/autoLock/autoUnlock/find）
enum ControlAction: String, CaseIterable {
    case unlock
    case lock
    case seat
    case tank
    case seatDoublePress
    case autoLock
    case autoUnlock
    case find

    var title: String {
        switch self {
        case .unlock: return "解锁"
        case .lock: return "上锁"
        case .seat: return "开座桶"
        case .tank: return "开油箱"
        case .seatDoublePress: return "双击座桶"
        case .autoLock: return "自动上锁"
        case .autoUnlock: return "自动解锁"
        case .find: return "寻车"
        }
    }

    var icon: String {
        switch self {
        case .unlock: return "lock.open.fill"
        case .lock: return "lock.fill"
        case .seat, .seatDoublePress: return "shippingbox.fill"
        case .tank: return "fuelpump.fill"
        case .autoLock, .autoUnlock: return "key.fill"
        case .find: return "light.beacon.max.fill"
        }
    }
}

// 控制结果（还原自状态码）
enum ControlOutcome {
    case success
    case ackTimeout          // action_ack_timeout
    case missingReadback     // action_ack_missing_readback
    case disabled            // all_actions_disabled
    case unsupported         // unsupportedAction
    case failed              // automatic_lock_failed 等

    var label: String {
        switch self {
        case .success: return "成功"
        case .ackTimeout: return "应答超时"
        case .missingReadback: return "缺少回读"
        case .disabled: return "动作被禁用"
        case .unsupported: return "不支持的动作"
        case .failed: return "失败"
        }
    }
}

// 控制请求
struct ControlRequest: Identifiable {
    let id = UUID()
    let action: ControlAction
    let channel: ControlChannel
    let timestamp: Date
}

// 控制日志条目（还原自 ControlLogEntry/ControlLogReason）
struct ControlLogEntry: Identifiable {
    let id = UUID()
    let action: ControlAction
    let outcome: ControlOutcome
    let reason: String?
    let channel: ControlChannel
    let timestamp: Date
}

// 控制日志归档/导出（还原自 ControlLogArchive/ControlLogExport）
final class ControlLogStore: ObservableObject {
    @Published var entries: [ControlLogEntry] = []

    func append(_ entry: ControlLogEntry) {
        entries.insert(entry, at: 0)
    }

    func export() -> String {
        entries.map { "\($0.timestamp) \($0.action.rawValue) \($0.outcome.label) \($0.reason ?? "")" }
            .joined(separator: "\n")
    }
}
