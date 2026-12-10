// MyZontesClone/MyZontes/MyZontesApp.swift
import SwiftUI

@main
struct MyZontesCloneApp: App {
    @StateObject private var auth = AuthManager.shared
    @StateObject private var model = AppModel.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isLoggedIn {
                    MainTabView()
                        .environmentObject(model)
                        .environmentObject(auth)
                } else {
                    LoginView()
                        .environmentObject(auth)
                }
            }
            .preferredColorScheme(.dark)
            .task {
                if auth.isLoggedIn {
                    await model.refreshAll()
                }
            }
        }
    }
}
