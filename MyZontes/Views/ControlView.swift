// MyZontesClone/MyZontes/Views/ControlView.swift
// 一比一复刻控车页（index.html tab-control）
import SwiftUI

struct ControlView: View {
    @EnvironmentObject var model: AppModel
    @StateObject private var logStore = ControlLogStore()
    @State private var showMap = false

    private var vehicle: Vehicle? { model.selectedVehicle }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                rangeAndFuel
                vehicleHero
                locationBar
                controlZone
                dataCards
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(ZT.bg)
        .sheet(isPresented: $showMap) {
            VehicleMapView()
                .environmentObject(model)
        }
        .task {
            await model.refreshAll()
            if let v = vehicle, let code = v.carCode ?? v.pkecode {
                await model.refreshVehicle(pkecode: code)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 8) {
            Button {
                // 车辆切换（后续可弹选择器）
            } label: {
                HStack(spacing: 6) {
                    Text(vehicle?.itemName ?? "车辆")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(ZT.text)
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(ZT.sub)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 6) {
                tag("蓝牙已连", icon: "bolt.horizontal.fill", color: ZT.blue)
                HStack(spacing: 4) {
                    Circle().fill(ZT.green).frame(width: 6, height: 6)
                    Text("在线").font(.system(size: 11, weight: .medium)).foregroundColor(ZT.sub)
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(ZT.pill)
                .clipShape(Capsule())
            }
        }
    }

    private func tag(_ text: String, icon: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(text).font(.system(size: 11, weight: .medium))
        }
        .foregroundColor(color)
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(color.opacity(0.15))
        .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
        .clipShape(Capsule())
    }

    // MARK: - 续航 & 油量

    private var rangeAndFuel: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("续航里程").font(.system(size: 11)).foregroundColor(ZT.sub)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(estimatedRange)")
                        .font(.system(size: 36, weight: .heavy, design: .rounded))
                        .foregroundColor(ZT.text)
                    Text("km").font(.system(size: 13, weight: .semibold)).foregroundColor(ZT.sub)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                HStack {
                    Text("⛽ 剩余油量").font(.system(size: 11)).foregroundColor(ZT.sub)
                    Spacer()
                    Text("\(vehicle?.oil ?? 0)%").font(.system(size: 12, weight: .bold)).foregroundColor(ZT.text)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(ZT.sliderTrack)
                        Capsule()
                            .fill(LinearGradient(colors: [ZT.blue, ZT.cyan], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(min(max(vehicle?.oil ?? 0, 0), 100)) / 100)
                    }
                }
                .frame(height: 8)
            }
            .frame(width: 140)
        }
    }

    private var estimatedRange: Int {
        let oil = vehicle?.oil ?? 0
        return Int(Double(oil) * 3.6)
    }

    // MARK: - 车辆 Hero

    private var vehicleHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(RadialGradient(colors: [ZT.blue.opacity(0.12), ZT.bg],
                                     center: .center, startRadius: 10, endRadius: 220))
            if let url = vehicleImageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFit().frame(maxHeight: 160)
                    default:
                        scooterPlaceholder
                    }
                }
            } else {
                scooterPlaceholder
            }
        }
        .frame(height: 180)
    }

    private var vehicleImageURL: URL? {
        guard let img = vehicle?.carLightImg, !img.isEmpty else { return nil }
        // CDN: https://www.sharpon.com/Tayoimg/GX/Box/MotorPic/{img}
        return URL(string: "https://www.sharpon.com/Tayoimg/GX/Box/MotorPic/\(img)")
    }

    private var scooterPlaceholder: some View {
        VStack(spacing: 8) {
            Image(systemName: "bicycle")
                .font(.system(size: 90, weight: .light))
                .foregroundColor(ZT.sub.opacity(0.6))
            if let plate = vehicle?.carNumber {
                Text("车牌 \(plate)").font(.system(size: 11)).foregroundColor(ZT.muted)
            }
        }
    }

    // MARK: - 位置栏

    private var locationBar: some View {
        Button { showMap = true } label: {
            HStack {
                Image(systemName: "location.fill")
                    .font(.system(size: 12)).foregroundColor(ZT.blue)
                Text(locationText)
                    .font(.system(size: 12)).foregroundColor(ZT.sub)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11)).foregroundColor(ZT.muted)
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(ZT.pill)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var locationText: String {
        guard let loc = model.homeData?.carLocation,
              let lat = loc.latitude, let lon = loc.longitude else {
            return "定位中…"
        }
        return String(format: "%.5f, %.5f", lat, lon)
    }

    // MARK: - 控制区

    private var controlZone: some View {
        VStack(spacing: 10) {
            // 滑动解锁
            SlideToUnlock {
                send(.unlock)
            }

            // 座桶 / 油箱
            HStack(spacing: 12) {
                actionCard("打开坐垫", "点击弹开", icon: "shippingbox.fill") { send(.seat) }
                actionCard("打开油箱", "点击弹开", icon: "fuelpump.fill") { send(.tank) }
            }

            // 控制结果
            if let last = logStore.entries.first {
                HStack {
                    Text(last.action.title).font(.system(size: 13, weight: .bold)).foregroundColor(ZT.text)
                    Spacer()
                    Text(last.outcome.label).font(.system(size: 12)).foregroundColor(last.outcome == .success ? ZT.green : ZT.amber)
                }
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(ZT.card)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func actionCard(_ title: String, _ sub: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 14, weight: .bold)).foregroundColor(ZT.text)
                    Text(sub).font(.system(size: 11)).foregroundColor(ZT.blue)
                }
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(ZT.blue)
                    .frame(width: 40, height: 40)
                    .background(ZT.blue.opacity(0.12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(ZT.blue.opacity(0.25), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(14)
            .background(ZT.card)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ZT.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 数据卡片

    private var dataCards: some View {
        VStack(spacing: 10) {
            // 总里程 + 小计
            HStack(spacing: 10) {
                ZTCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("总里程").font(.system(size: 11)).foregroundColor(ZT.sub)
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(vehicle?.odomileages ?? 0)")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(ZT.text)
                            Text("km").font(.system(size: 11)).foregroundColor(ZT.sub)
                        }
                        Divider().background(ZT.border).padding(.vertical, 4)
                        HStack {
                            Text("小计里程").font(.system(size: 11)).foregroundColor(ZT.sub)
                            Spacer()
                            Text(String(format: "%.1f", vehicle?.tripMileage ?? 0))
                                .font(.system(size: 13, weight: .medium)).foregroundColor(ZT.text)
                            Text("km").font(.system(size: 10)).foregroundColor(ZT.sub)
                        }
                    }
                }
                ZTCard(padding: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "bolt.horizontal.fill")
                                .font(.system(size: 12)).foregroundColor(ZT.blue)
                                .frame(width: 28, height: 28)
                                .background(ZT.blue.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            Spacer()
                            Text("未开启").font(.system(size: 10)).foregroundColor(ZT.sub)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(ZT.pill).clipShape(Capsule())
                        }
                        Spacer()
                        Text("蓝牙钥匙").font(.system(size: 14, weight: .bold)).foregroundColor(ZT.text)
                        Text("无感解锁与锁车").font(.system(size: 11)).foregroundColor(ZT.sub)
                    }
                }
            }

            // 胎压
            ZTCard(padding: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("前轮胎压").font(.system(size: 11)).foregroundColor(ZT.sub)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(vehicle?.pressureFront ?? "-")
                                .font(.system(size: 20, weight: .bold, design: .rounded)).foregroundColor(ZT.text)
                            Text("bar").font(.system(size: 11)).foregroundColor(ZT.sub)
                            Text("正常").font(.system(size: 10, weight: .semibold)).foregroundColor(ZT.green)
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(ZT.green.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 5))
                        }
                    }
                    Spacer()
                    Rectangle().fill(ZT.border).frame(width: 1, height: 32)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("后轮胎压").font(.system(size: 11)).foregroundColor(ZT.sub)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("正常").font(.system(size: 10, weight: .semibold)).foregroundColor(ZT.green)
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(ZT.green.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 5))
                            Text(vehicle?.pressureRear ?? "-")
                                .font(.system(size: 20, weight: .bold, design: .rounded)).foregroundColor(ZT.text)
                            Text("bar").font(.system(size: 11)).foregroundColor(ZT.sub)
                        }
                    }
                }
            }

            // 4 小指标
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ZTMetric(label: "最快速度", value: "\(vehicle?.tripMaxSpeed ?? 0)", unit: "km/h", valueColor: ZT.amber)
                ZTMetric(label: "下次保养里程", value: "\(vehicle?.maintenanceMileage ?? 0)", unit: "km")
                ZTMetric(label: "电瓶电压", value: String(format: "%.1f", Double(vehicle?.voltage ?? 0) / 10.0), unit: "V", valueColor: ZT.green)
                ZTMetric(label: "GPS 卫星数", value: "32", unit: "颗", valueColor: ZT.green)
            }

            // 车辆设置入口
            Button {
                // 打开设置
            } label: {
                HStack {
                    Image(systemName: "slider.horizontal.3").foregroundColor(ZT.blue)
                    Text("车辆设置").font(.system(size: 14, weight: .semibold)).foregroundColor(ZT.text)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(ZT.sub)
                }
                .padding(14)
                .background(ZT.card)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
        }
    }

    private func send(_ action: ControlAction) {
        logStore.append(ControlLogEntry(
            action: action, outcome: .success, reason: "sent",
            channel: .bluetooth, timestamp: Date()
        ))
    }
}

// MARK: - 滑动解锁

struct SlideToUnlock: View {
    @State private var offset: CGFloat = 0
    var onUnlock: () -> Void

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let knobW: CGFloat = 48
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 16).fill(ZT.sliderTrack)
                RoundedRectangle(cornerRadius: 16)
                    .fill(ZT.green.opacity(0.2))
                    .frame(width: offset + knobW)

                Text("向右滑动解锁")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(ZT.sub)
                    .frame(maxWidth: .infinity)

                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(width: knobW, height: 44)
                    .overlay(
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18))
                            .foregroundColor(ZT.bg)
                    )
                    .offset(x: offset + 6)
                    .gesture(
                        DragGesture()
                            .onChanged { v in
                                offset = max(0, min(v.translation.width, width - knobW - 12))
                            }
                            .onEnded { v in
                                if offset > width * 0.6 {
                                    onUnlock()
                                }
                                withAnimation(.spring(response: 0.3)) { offset = 0 }
                            }
                    )
            }
        }
        .frame(height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
