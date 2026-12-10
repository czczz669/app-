// MyZontesClone/MyZontes/Networking/AuthManager.swift
// 复刻自 ZontesPasswordAuthenticator + KeychainAuthorizedSessionStore
import Foundation
import Security

@MainActor
final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var isLoggedIn = false
    @Published var user: UserCenterData?

    private let service = "RZH8ZDAF37.com.qaqwq.yifangriding"
    private let account = "x-token"

    init() {
        isLoggedIn = (loadToken() != nil)
        APIClient.shared.token = loadToken()
    }

    // MARK: - 登录

    func login(phone: String, password: String) async throws {
        let resp = try await APIClient.shared.login(phone: phone, password: password)
        if let token = resp.token {
            saveToken(token)
            APIClient.shared.token = token
            isLoggedIn = true
        }
    }

    func logout() {
        deleteToken()
        APIClient.shared.token = nil
        isLoggedIn = false
        user = nil
    }

    // MARK: - Keychain 存取

    private func saveToken(_ token: String) {
        guard let data = token.data(using: .utf8) else { return }
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    private func loadToken() -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func deleteToken() {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
