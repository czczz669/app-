// MyZontesClone/MyZontes/Views/TripView.swift
// 历史轨迹
import SwiftUI

struct TripView: View {
    @EnvironmentObject var model: AppModel
    @State private var points: [LocationPoint] = []
    @State private var isLoading = false
    @State private var errorText: String?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if points.isEmpty {
                ContentUnavailableView("暂无轨迹", systemImage: "point.topleft.down.curvedto.point.bottomright.up")
            } else {
                List(points) { p in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(p.time ?? "-").font(.subheadline)
                        HStack {
                            Text(String(format: "%.5f, %.5f", p.latitude ?? 0, p.longitude ?? 0))
                                .font(.caption.monospaced())
                            Spacer()
                            Text("\(p.speed ?? 0) km/h").font(.caption)
                            Text("\(p.voltage ?? 0)V").font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("历史轨迹")
        .task { await load() }
    }

    private func load() async {
        guard let v = model.selectedVehicle,
              let code = v.carCode ?? v.pkecode else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            // 默认拉最近一天；日期格式按后端约定
            let start = "2026-12-01 00:00:00"
            let end = "2026-12-31 23:59:59"
            let resp = try await APIClient.shared.getHistoryLocation(pkecode: code, start: start, end: end)
            points = resp.data ?? []
        } catch {
            errorText = error.localizedDescription
        }
    }
}
