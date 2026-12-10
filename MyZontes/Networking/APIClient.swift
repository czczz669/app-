// MyZontesClone/MyZontes/Networking/APIClient.swift
// 复刻自 MyZontes 的 Network4510Client
import Foundation

final class APIClient {
    static let shared = APIClient()

    let baseURL = URL(string: "https://tbox.zontesmotor.com/zontespkeapp/api")!

    var token: String?

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 30
        return URLSession(configuration: cfg)
    }()

    // MARK: - 通用请求

    func get<T: Decodable>(_ path: String,
                           query: [String: String]? = nil,
                           auth: Bool = true) async throws -> T {
        var url = baseURL.appendingPathComponent(path)
        if let query {
            var comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
            comps?.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
            if let u = comps?.url { url = u }
        }

        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if auth, let token { req.setValue(token, forHTTPHeaderField: "x-token") }

        let (data, _) = try await session.data(for: req)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - 业务接口

    /// 用户中心
    func getUserCenterData() async throws -> APIResponse<UserCenterData> {
        try await get("/pkeapp/gx/pke/carData/getUserCenterData")
    }

    /// 车辆列表
    func getMyMotorList() async throws -> APIResponse<[Vehicle]> {
        try await get("/pkeapp/motor/getMyMotorList")
    }

    /// 首页数据（含实时 GPS / 车况）
    func getHomeData(pkecode: String) async throws -> APIResponse<HomeData> {
        try await get("/pkeapp/gx/pke/carData/getHomeData",
                      query: ["pkecode": pkecode])
    }

    /// 实时车况
    func getDataService() async throws -> APIResponse<Vehicle> {
        try await get("/pkeapp/gx/pke/carData/getDataService")
    }

    /// 授权列表
    func getAuthorizationList() async throws -> APIResponse<AuthorizationList> {
        try await get("/pkeapp/gx/pke/authorization/getList")
    }

    /// 静态资源路径
    func getFileBaseUrl() async throws -> APIResponse<FileBaseUrl> {
        try await get("/pkeapp/file/baseUrl")
    }

    /// 历史轨迹
    func getHistoryLocation(pkecode: String,
                            start: String,
                            end: String) async throws -> APIResponse<[LocationPoint]> {
        let path = "/pkeapp/hbaseLocation/selectByCarCodeHbase/\(pkecode)"
        return try await get(path, query: ["startTime": start, "endTime": end])
    }

    // MARK: - 深度补全接口（逆向报告第 13 节，路径为推断，需实测确认）

    /// 公告/通知
    func getNotice() async throws -> APIResponse<[Announcement]> {
        try await get("/pkeapp/gx/pke/notice/getNotice")
    }

    /// 通知列表
    func getNotificationList() async throws -> APIResponse<[Announcement]> {
        try await get("/pkeapp/gx/pke/notice/getNotificationList")
    }

    /// 报警记录
    func getAlarmRecordList() async throws -> APIResponse<[AlarmRecord]> {
        try await get("/pkeapp/gx/pke/alarm/getAlarmRecordList")
    }

    /// 授权历史
    func getAuthHistoryList() async throws -> APIResponse<[AuthHistory]> {
        try await get("/pkeapp/gx/pke/authorization/getAuthHistoryList")
    }

    /// 授权菜单
    func getAuthMenuList() async throws -> APIResponse<[Authorization]> {
        try await get("/pkeapp/gx/pke/authorization/getAuthMenuList")
    }

    /// App 版本
    func getAppVersion() async throws -> APIResponse<String> {
        try await get("/pkeapp/gx/pke/app/getAppVersion")
    }

    // MARK: - 登录（MSBOX 协议）

    func login(phone: String, password: String) async throws -> LoginResponse {
        // 1. RSA 加密密码
        guard let encPassword = ZTCrypto.rsaEncrypt(password) else {
            throw ZTError.encryptionFailed
        }

        // 2. 组装 MSBOX 请求体
        let payload: [String: Any] = [
            "phone": phone,
            "password": encPassword
        ]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload),
              let enc = ZTCrypto.encryptPayload(jsonData) else {
            throw ZTError.encryptionFailed
        }

        // 3. 拼 operation 协议格式
        let body = "Operation-Type=com.tayo.msbox.login&Request-Data=\(enc.requestData)"
        // 登录路径：/pkeapp/gx/pke/login（mPaaS 网关，非 /login）
        guard let loginURL = URL(string: baseURL.absoluteString + "/pkeapp/gx/pke/login") else {
            throw ZTError.serverError("登录 URL 无效")
        }
        var req = URLRequest(url: loginURL)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.setValue(enc.encryptedKey, forHTTPHeaderField: "x-mgs-encryption")
        req.httpBody = body.data(using: .utf8)

        let (data, response) = try await session.data(for: req)
        let httpStatus = (response as? HTTPURLResponse)?.statusCode ?? -1
        let bodyStr = String(data: data, encoding: .utf8) ?? "<binary \(data.count) bytes>"
        print("[Login] HTTP \(httpStatus) body: \(bodyStr.prefix(500))")

        if httpStatus != 200 {
            throw ZTError.serverError("HTTP \(httpStatus): \(bodyStr.prefix(180))")
        }
        do {
            let resp = try JSONDecoder().decode(LoginResponse.self, from: data)
            if resp.token == nil {
                throw ZTError.serverError("响应无 token: \(bodyStr.prefix(180))")
            }
            return resp
        } catch let e as ZTError {
            throw e
        } catch {
            throw ZTError.serverError("解析失败: \(bodyStr.prefix(180))")
        }
    }
}

enum ZTError: Error, LocalizedError {
    case encryptionFailed
    case invalidResponse
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .encryptionFailed: return "加密失败"
        case .invalidResponse: return "响应无效"
        case .serverError(let msg): return "服务器: \(msg)"
        }
    }
}
