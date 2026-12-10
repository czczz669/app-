// MyZontesClone/MyZontes/Views/SettingsView.swift
// 设置
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var auth: AuthManager
    @EnvironmentObject var model: AppModel

    var body: some View {
        List {
            Section("账号") {
                if let u = auth.user {
                    LabeledContent("昵称", value: u.nickName ?? "-")
                    LabeledContent("用户ID", value: u.userCode ?? "-")
                }
                Button("退出登录", role: .destructive) {
                    auth.logout()
                }
            }

            Section("关于") {
                LabeledContent("版本", value: "0.3.2 (复刻)")
                LabeledContent("Bundle ID", value: "com.qaqwq.yifangriding")
                LabeledContent("后端", value: "tbox.zontesmotor.com")
            }
        }
        .navigationTitle("设置")
    }
}
