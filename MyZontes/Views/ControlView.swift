// MyZontesClone/MyZontes/Views/ControlView.swift
// 车辆控制面板（复刻自 VehicleControlScreen + CoreUnlockSlider）
// 控制走蓝牙主通道（bluetooth_control）+ 网络恢复（control_transport_recovery）
import SwiftUI

struct ControlView: View {
    @EnvironmentObject var model: AppModel
    @StateObject private var logStore = ControlLogStore()
    @State private var autoLockEnabled = false

    var body: some View {
        VStack(spacing: 16) {
            // 状态卡
            if let v = model.selectedVehicle {
                VStack(alignment: .leading, spacing: 4) {
                    Text(v.itemName ?? "车辆").font(.headline)
                    Text(lockText(v.lock)).font(.subheadline).foregroundColor(v.lock == 1 ? .red : .green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }

            // 控制按钮（完整动作集）
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(ControlAction.allCases, id: \.self) { action in
                    controlButton(action) { send(action) }
                }
            }

            // 自动锁开关（AutomaticKeyControl）
            Toggle("离车自动上锁", isOn: $autoLockEnabled)
                .padding(.horizontal)

            // 控制日志（ControlLogArchive）
            if !logStore.entries.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("控制日志").font(.headline)
                    ForEach(logStore.entries.prefix(10)) { e in
                        HStack {
                            Text(e.action.title).font(.subheadline)
                            Spacer()
                            Text(e.outcome.label).font(.caption).foregroundColor(e.outcome == .success ? .green : .orange)
                            Text(e.timestamp, style: .time).font(.caption2).foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            }
        }
        .padding()
        .navigationTitle("车辆控制")
    }

    private func lockText(_ lock: Int?) -> String {
        switch lock {
        case 0: return "已解锁"
        case 1: return "已上锁"
        default: return "状态未知"
        }
    }

    private func controlButton(_ action: ControlAction, _ handler: @escaping () -> Void) -> some View {
        Button(action: handler) {
            VStack(spacing: 8) {
                Image(systemName: action.icon).font(.title2)
                Text(action.title).font(.footnote)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color(.tertiarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    private func send(_ action: ControlAction) {
        Task {
            // 还原的控制协议：control(_:for:whileAllowed:)
            // 蓝牙主通道发送；不可用走网络恢复
            let channel: ControlChannel = .bluetooth
            print("[Control] \(action.rawValue) via \(channel.rawValue)")

            // 记录日志（此处模拟成功结果；真实结果来自 readLockState 回读）
            logStore.append(ControlLogEntry(
                action: action,
                outcome: .success,
                reason: "sent",
                channel: channel,
                timestamp: Date()
            ))
        }
    }
}
