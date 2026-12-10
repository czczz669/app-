// MyZontesClone/MyZontes/Views/LoginView.swift
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthManager
    @State private var phone = ""
    @State private var password = ""
    @State private var isLoggingIn = false
    @State private var errorText: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("My Zontes")
                .font(.largeTitle.bold())

            TextField("手机号", text: $phone)
                .keyboardType(.phonePad)
                .textFieldStyle(.roundedBorder)

            SecureField("密码", text: $password)
                .textContentType(.password)
                .textFieldStyle(.roundedBorder)

            if let errorText {
                Text(errorText).foregroundColor(.red).font(.footnote)
                    .multilineTextAlignment(.center)
            }

            Button {
                Task { await doLogin() }
            } label: {
                if isLoggingIn {
                    ProgressView()
                } else {
                    Text("登录").frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(phone.isEmpty || password.isEmpty || isLoggingIn)

            if phone.isEmpty || password.isEmpty {
                Text("请先输入手机号和密码").font(.caption).foregroundColor(.secondary)
            }
        }
        .padding()
    }

    private func doLogin() async {
        isLoggingIn = true
        errorText = nil
        defer { isLoggingIn = false }
        do {
            try await auth.login(phone: phone, password: password)
        } catch {
            errorText = error.localizedDescription
        }
    }
}
