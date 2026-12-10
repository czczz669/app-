// MyZontesClone/MyZontes/Views/TripView.swift
// 复刻行程页（index.html tab-trips）
import SwiftUI

struct TripView: View {
    @EnvironmentObject var model: AppModel
    @State private var points: [LocationPoint] = []
    @State private var isLoading = false

    private var vehicle: Vehicle? { model.selectedVehicle }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack {
                    Text("行程").font(.system(size: 20, weight: .bold)).foregroundColor(ZT.text)
                    Spacer()
                    HStack(spacing: 0) {
                        pillTab("今天", active: true)
                        pillTab("近7天", active: false)
                    }
                    .background(ZT.pill).clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // 汇总
                ZTCard(padding: 14) {
                    HStack {
                        stat("累计里程", String(format: "%.1f", vehicle?.tripMileage ?? 0), "km")
                        Divider().frame(height: 32).background(ZT.border)
                        stat("骑行时长", "2.6", "小时")
                        Divider().frame(height: 32).background(ZT.border)
                        stat("最快速度", "\(vehicle?.tripMaxSpeed ?? 0)", "km/h", color: ZT.amber)
                    }
                }

                // 轨迹图
                ZTCard(padding: 0) {
                    VStack(spacing: 0) {
                        ZStack {
                            Rectangle().fill(ZT.stage).frame(height: 170)
                            if points.count > 1 {
                                TripPathLine(points: points)
                            } else {
                                Text("暂无轨迹数据").font(.system(size: 12)).foregroundColor(ZT.muted)
                            }
                        }
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("最近行程").font(.system(size: 14, weight: .bold)).foregroundColor(ZT.text)
                                Text("\(points.count) 个定位点").font(.system(size: 11)).foregroundColor(ZT.sub)
                            }
                            Spacer()
                            Text(String(format: "%.1f", vehicle?.tripMileage ?? 0) + " km")
                                .font(.system(size: 16, weight: .bold)).foregroundColor(ZT.text)
                        }
                        .padding(14)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(ZT.bg)
        .task { await load() }
    }

    private func pillTab(_ t: String, active: Bool) -> some View {
        Text(t)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(active ? .white : ZT.sub)
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(active ? ZT.blue : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func stat(_ label: String, _ value: String, _ unit: String, color: Color = ZT.text) -> some View {
        VStack(spacing: 2) {
            Text(label).font(.system(size: 10)).foregroundColor(ZT.sub)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(color)
                Text(unit).font(.system(size: 9)).foregroundColor(ZT.sub)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func load() async {
        guard let v = vehicle, let code = v.carCode ?? v.pkecode else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let resp = try await APIClient.shared.getHistoryLocation(
                pkecode: code, start: "2026-12-01 00:00:00", end: "2026-12-31 23:59:59")
            points = resp.data ?? []
        } catch {}
    }
}

/// 简易轨迹折线
struct TripPathLine: View {
    let points: [LocationPoint]

    var body: some View {
        GeometryReader { geo in
            let pts = points.compactMap { p -> CGPoint? in
                guard let lat = p.latitude, let lon = p.longitude else { return nil }
                return CGPoint(x: lon, y: lat)
            }
            if pts.count > 1 {
                let minX = pts.map(\.x).min()!, maxX = pts.map(\.x).max()!
                let minY = pts.map(\.y).min()!, maxY = pts.map(\.y).max()!
                let w = max(maxX - minX, 0.0001)
                let h = max(maxY - minY, 0.0001)
                let scale: CGFloat = 0.8
                let mapped = pts.map { p in
                    CGPoint(
                        x: geo.size.width * (0.1 + scale * (p.x - minX) / w),
                        y: geo.size.height * (1 - 0.1 - scale * (p.y - minY) / h)
                    )
                }
                Path { path in
                    path.move(to: mapped[0])
                    for p in mapped.dropFirst() { path.addLine(to: p) }
                }
                .stroke(ZT.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
        }
    }
}
