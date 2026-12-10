// MyZontesClone/MyZontes/Views/HomeView.swift
import SwiftUI

struct HomeView: View {
    @EnvironmentObject var model: AppModel
    @EnvironmentObject var auth: AuthManager

    var body: some View {
        NavigationStack {
            List {
                // 车辆选择
                Section("车辆") {
                    Picker("选择车辆", selection: vehicleBinding) {
                        ForEach(model.vehicles) { v in
                            Text(v.itemName ?? v.carCode ?? "车辆").tag(v.id ?? 0)
                        }
                    }
                    if let v = model.selectedVehicle {
                        VehicleInfoView(vehicle: v)
                    }
                }

                // 实时车况
                if let home = model.homeData?.myCarData {
                    Section("实时车况") {
                        VehicleReadingView(vehicle: home)
                    }
                }

                // 位置
                if let loc = model.homeData?.carLocation,
                   let lat = loc.latitude, let lon = loc.longitude {
                    Section("位置") {
                        Text(String(format: "%.5f, %.5f", lat, lon))
                            .font(.system(.body, design: .monospaced))
                    }
                }

                // 授权
                if !model.authorizations.isEmpty {
                    Section("授权") {
                        ForEach(model.authorizations) { a in
                            VStack(alignment: .leading) {
                                Text(a.name ?? a.mobile ?? "-")
                                Text("有效期 \(a.startTime ?? "") ~ \(a.endTime ?? "")")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }

                // 功能入口
                Section("功能") {
                    NavigationLink("车辆控制") { ControlView() }
                    NavigationLink("历史轨迹") { TripView() }
                    NavigationLink("设置") { SettingsView() }
                }

                // 操作
                Section {
                    Button("刷新数据") {
                        Task {
                            await model.refreshAll()
                            if let v = model.selectedVehicle,
                               let code = v.carCode ?? v.pkecode {
                                await model.refreshVehicle(pkecode: code)
                            }
                        }
                    }
                    Button("退出登录", role: .destructive) {
                        auth.logout()
                    }
                }
            }
            .navigationTitle("My Zontes")
            .toolbar {
                if model.isLoading { ProgressView() }
            }
            .refreshable {
                await model.refreshAll()
            }
        }
    }

    private var vehicleBinding: Binding<Int> {
        Binding(
            get: { model.selectedVehicle?.id ?? 0 },
            set: { newID in
                model.selectedVehicle = model.vehicles.first { $0.id == newID }
                Task {
                    if let v = model.selectedVehicle,
                       let code = v.carCode ?? v.pkecode {
                        await model.refreshVehicle(pkecode: code)
                    }
                }
            }
        )
    }
}

// MARK: - 车辆信息

struct VehicleInfoView: View {
    let vehicle: Vehicle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(vehicle.itemName ?? "-").font(.headline)
            if let vin = vehicle.cheJia { Text("VIN: \(vin)").font(.caption) }
            if let engine = vehicle.faDongJi { Text("发动机: \(engine)").font(.caption) }
            if let plate = vehicle.carNumber { Text("车牌: \(plate)").font(.caption) }
        }
    }
}

// MARK: - 车况读数

struct VehicleReadingView: View {
    let vehicle: Vehicle

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            metric("电压", "\(vehicle.voltage ?? 0)V")
            metric("里程", "\(vehicle.odomileages ?? 0)km")
            metric("速度", "\(vehicle.speed ?? 0)km/h")
            metric("油量", "\(vehicle.oil ?? 0)")
            metric("胎压前", vehicle.pressureFront ?? "-")
            metric("胎压后", vehicle.pressureRear ?? "-")
        }
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading) {
            Text(label).font(.caption).foregroundColor(.secondary)
            Text(value).font(.title3.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}
