// MyZontesClone/MyZontes/MyZontesApp.swift
// SwiftUI 入口
import SwiftUI

@main
struct MyZontesCloneApp: App {
    @StateObject private var auth = AuthManager.shared
    @StateObject private var model = AppModel.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isLoggedIn {
                    HomeView()
                        .environmentObject(model)
                        .environmentObject(auth)
                } else {
                    LoginView()
                        .environmentObject(auth)
                }
            }
            .task {
                if auth.isLoggedIn {
                    await model.refreshAll()
                }
            }
        }
    }
}
