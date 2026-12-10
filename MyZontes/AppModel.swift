// MyZontesClone/MyZontes/AppModel.swift
// 复刻自 MyZontes 的 AppModel（全局 ObservableObject）
import Foundation
import Combine

@MainActor
final class AppModel: ObservableObject {
    static let shared = AppModel()

    // 车辆
    @Published var vehicles: [Vehicle] = []
    @Published var selectedVehicle: Vehicle?
    @Published var homeData: HomeData?

    // 授权
    @Published var authorizations: [Authorization] = []

    // 状态
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    // MARK: - 数据拉取

    func refreshAll() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let userTask = api.getUserCenterData()
            async let motorTask = api.getMyMotorList()
            async let authTask = api.getAuthorizationList()

            let user = try await userTask
            let motors = try await motorTask
            let auth = try await authTask

            AuthManager.shared.user = user.data
            vehicles = motors.data ?? []
            authorizations = (auth.data?.authorizationList ?? []) + (auth.data?.authorizedList ?? [])

            if selectedVehicle == nil {
                selectedVehicle = vehicles.first
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshVehicle(pkecode: String) async {
        do {
            let home = try await api.getHomeData(pkecode: pkecode)
            homeData = home.data
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshDataService() async {
        guard let v = selectedVehicle else { return }
        do {
            let svc = try await api.getDataService()
            if let data = svc.data {
                // 合并到当前车辆
                if let idx = vehicles.firstIndex(where: { $0.carCode == v.carCode || $0.pkecode == v.pkecode }) {
                    vehicles[idx] = data
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
