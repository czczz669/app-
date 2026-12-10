// MyZontesClone/MyZontes/Views/VehicleMapView.swift
// 车辆定位地图
import SwiftUI
import MapKit

struct VehicleMapView: View {
    @EnvironmentObject var model: AppModel
    @Environment(\.dismiss) private var dismiss

    private var coordinate: CLLocationCoordinate2D? {
        guard let loc = model.homeData?.carLocation,
              let lat = loc.latitude, let lon = loc.longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                if let coord = coordinate {
                    Map(initialPosition: .region(MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                    ))) {
                        Marker("车辆", coordinate: coord)
                            .tint(ZT.blue)
                    }
                } else {
                    ZT.bg
                    Text("暂无车辆位置").foregroundColor(ZT.sub)
                }
            }
            .navigationTitle("车辆定位")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .task {
                guard let v = model.selectedVehicle, let code = v.carCode ?? v.pkecode else { return }
                await model.refreshVehicle(pkecode: code)
            }
        }
    }
}
