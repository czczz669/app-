// MyZontesClone/MyZontes/Views/MineView.swift
// 复刻我的页（index.html tab-mine）
import SwiftUI
import UIKit

struct MineView: View {
    @EnvironmentObject var model: AppModel
    @EnvironmentObject var auth: AuthManager

    private var user: UserCenterData? { auth.user }
    private var vehicle: Vehicle? { model.selectedVehicle }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Text("我的").font(.system(size: 20, weight: .bold)).foregroundColor(ZT.text)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // 用户卡
                ZTCard(padding: 16) {
                    VStack(spacing: 14) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [ZT.blue, ZT.indigo],
                                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 48, height: 48)
                                Text("车主").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(user?.nickName ?? "车主")
                                    .font(.system(size: 16, weight: .bold)).foregroundColor(ZT.text)
                                Text(vehicle?.itemName ?? "车辆")
                                    .font(.system(size: 11)).foregroundColor(ZT.sub)
                            }
                            Spacer()
                        }

                        Divider().background(ZT.border)

                        VStack(spacing: 8) {
                            infoRow("车架号", vehicle?.cheJia ?? "-", copyable: true)
                            infoRow("发动机号", vehicle?.faDongJi ?? "-")
                            infoRow("用户ID", user?.userCode ?? "-")
                        }
                    }
                }

                // 菜单
                ZTCard(padding: 0) {
                    VStack(spacing: 0) {
                        menuRow("切换车辆", value: vehicle?.itemName ?? "-") {}
                        Divider().background(ZT.border).padding(.leading, 16)
                        menuRow("外观主题", value: "深色主题", valueColor: ZT.blue) {}
                        Divider().background(ZT.border).padding(.leading, 16)
                        menuRow("导出日志", value: "") {}
                        Divider().background(ZT.border).padding(.leading, 16)
                        Button {
                            auth.logout()
                        } label: {
                            Text("退出登录")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(ZT.rose)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(ZT.bg)
    }

    private func infoRow(_ label: String, _ value: String, copyable: Bool = false) -> some View {
        HStack {
            Text(label).font(.system(size: 11)).foregroundColor(ZT.sub)
            Spacer()
            if copyable {
                Button {
                    UIPasteboard.general.string = value
                } label: {
                    HStack(spacing: 4) {
                        Text(value).font(.system(size: 12, weight: .medium)).foregroundColor(ZT.text)
                        Text("复制").font(.system(size: 10)).foregroundColor(ZT.blue)
                    }
                }
                .buttonStyle(.plain)
            } else {
                Text(value).font(.system(size: 12, weight: .medium)).foregroundColor(ZT.text)
            }
        }
    }

    private func menuRow(_ title: String, value: String, valueColor: Color = ZT.sub, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(.system(size: 14, weight: .medium)).foregroundColor(ZT.text)
                Spacer()
                if !value.isEmpty {
                    Text(value).font(.system(size: 12)).foregroundColor(valueColor)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 11)).foregroundColor(ZT.sub)
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}
