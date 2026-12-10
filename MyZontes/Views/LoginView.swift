// MyZontesClone/MyZontes/Views/LoginView.swift
// 一比一复刻 index.html 登录页（品牌 + 账号 + 密码 + 登录）
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthManager
    @State private var account = ""
    @State private var password = ""
    @State private var isLoggingIn = false
    @State private var errorText: String?
    @State private var showPassword = false

    var body: some View {
        ZStack {
            ZT.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 60)

                    // 品牌区
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [ZT.blue, ZT.indigo],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 78, height: 78)
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(.white)
                        }
                        Text("My Zontes")
                            .font(.system(size: 34, weight: .heavy))
                            .foregroundColor(ZT.text)
                        Text("第三方控车 APP")
                            .font(.system(size: 13))
                            .foregroundColor(ZT.sub)
                    }

                    // 表单
                    VStack(spacing: 16) {
                        field("账号") {
                            TextField("手机号或账号", text: $account)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.phonePad)
                                .foregroundColor(ZT.text)
                        }
                        field("密码") {
                            HStack {
                                if showPassword {
                                    TextField("请输入密码", text: $password)
                                        .foregroundColor(ZT.text)
                                } else {
                                    SecureField("请输入密码", text: $password)
                                        .foregroundColor(ZT.text)
                                }
                                Button(showPassword ? "隐藏" : "显示") {
                                    showPassword.toggle()
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(ZT.blue)
                            }
                        }

                        if let errorText {
                            Text(errorText)
                                .font(.system(size: 12))
                                .foregroundColor(ZT.red)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button {
                            Task { await doLogin() }
                        } label: {
                            HStack {
                                if isLoggingIn { ProgressView().tint(.white) }
                                Text(isLoggingIn ? "登录中…" : "登录")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(account.isEmpty || password.isEmpty ? ZT.blue.opacity(0.4) : ZT.blue)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                        }
                        .disabled(account.isEmpty || password.isEmpty || isLoggingIn)

                        Button("填入演示账号") {
                            account = "13700005457"
                            password = "demo123"
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(ZT.sub)
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                    Text("原型演示 · 使用演示账号体验流程")
                        .font(.system(size: 11))
                        .foregroundColor(ZT.muted)
                        .padding(.bottom, 20)
                }
            }
        }
    }

    @ViewBuilder
    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(ZT.sub)
            content()
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(ZT.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 14).stroke(ZT.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func doLogin() async {
        isLoggingIn = true
        errorText = nil
        defer { isLoggingIn = false }
        do {
            try await auth.login(phone: account, password: password)
        } catch {
            errorText = error.localizedDescription
        }
    }
}
