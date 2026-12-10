// MyZontesClone/MyZontes/Models/Models.swift
// 复刻自 MyZontes 0.3.2 逆向还原（数据模型字段对齐后端 JSON）
import Foundation

// MARK: - 通用响应

struct APIResponse<T: Decodable>: Decodable {
    let code: Int
    let msg: String
    let data: T?
}

// MARK: - 用户

struct UserCenterData: Decodable {
    let avatarPath: String?
    let byMyAuthorCarCount: Int?
    let myAuthorCarCount: Int?
    let myCarCount: Int?
    let nickName: String?
    let pkeCode: String?
    let userCode: String?
    let userType: String?
}

// MARK: - 车辆

struct Vehicle: Decodable, Identifiable {
    let id: Int?
    let carCode: String?          // 与 pkecode 等价
    let pkecode: String?
    let cheJia: String?           // VIN 车架号
    let faDongJi: String?         // 发动机号
    let itemCode: String?
    let itemName: String?
    let categoryCode: String?
    let carNumber: String?
    let dDate: String?
    let mcuid: String?            // 车载设备 ID
    let imsi: String?             // 车载 SIM 卡 IMSI
    let authorizationState: String?
    let latitude: Double?
    let longitude: Double?
    let lock: Int?
    let mode: Int?
    let oil: Int?
    let oilAuse: Double?
    let voltage: Int?
    let speed: Int?
    let speedAverage: Int?
    let tripMileage: Double?
    let tripMaxSpeed: Int?
    let odomileages: Int?
    let maintenanceMileage: Int?
    let rideTimes: Int?
    let pressureFront: String?
    let pressureRear: String?
    let waterTemp: Int?
    let course: String?
    let firmWareCode: String?
    let faultCode: String?
    // 深度补全（逆向报告第 13 节）
    let rangeKM: Int?                 // 续航
    let range: Int?
    let odometerKM: Double?           // 总里程
    let totalMileageKM: Double?
    let tripMileageKM: Double?
    let maxSpeedKPH: Int?
    let averageSpeedKPH: Double?
    let serviceRemainingKM: Int?      // 保养剩余
    let frontTireBar: Double?
    let frontTireKPa: Double?
    let rearTireBar: Double?
    let rearTireKPa: Double?
    let ambientLight: String?         // 氛围灯
    let supportsAmbientLight: Bool?
    let coordinateSystem: String?     // gcj02 / wgs84
    let parkingBrakeAlarm: Bool?
    let emergencyStopSignal: Bool?
    // 车辆图片（CDN 文件名）
    let carLightImg: String?
    let indexImg: String?
    let smallImg: String?

    var location: (lat: Double, lon: Double)? {
        guard let latitude, let longitude else { return nil }
        return (latitude, longitude)
    }

    enum CodingKeys: String, CodingKey {
        case id, carCode, pkecode, cheJia, faDongJi, itemCode, itemName
        case categoryCode, carNumber, dDate, mcuid, imsi, authorizationState
        case latitude, longitude, lock, mode, oil, oilAuse, voltage, speed
        case speedAverage, tripMileage, tripMaxSpeed, odomileages
        case maintenanceMileage, rideTimes, pressureFront, pressureRear
        case waterTemp, course, firmWareCode, faultCode
        case rangeKM, range, odometerKM, totalMileageKM, tripMileageKM
        case maxSpeedKPH, averageSpeedKPH, serviceRemainingKM
        case frontTireBar, frontTireKPa, rearTireBar, rearTireKPa
        case ambientLight, supportsAmbientLight, coordinateSystem
        case parkingBrakeAlarm, emergencyStopSignal
        case carLightImg, indexImg, smallImg
    }
}

struct HomeData: Decodable {
    let carLocation: CarLocation?
    let isAuthUser: Bool?
    let isMyPke: Int?
    let myCarData: Vehicle?
    let istate: String?
    let chaseMode: String?
    let freezingMode: String?
}

struct CarLocation: Decodable {
    let latitude: Double?
    let longitude: Double?
}

// MARK: - 授权

struct Authorization: Decodable, Identifiable {
    let id: Int?
    let byUserCode: String?
    let carNumber: String?
    let name: String?
    let mobile: String?
    let startTime: String?
    let endTime: String?
    let itemName: String?
    let smallImg: String?
}

struct AuthorizationList: Decodable {
    let authorizationList: [Authorization]?
    let authorizedList: [Authorization]?
    let authOverTime: String?
}

// MARK: - 历史轨迹点

struct LocationPoint: Decodable, Identifiable {
    let id = UUID()
    let address: String?
    let carCode: String?
    let latitude: Double?
    let longitude: Double?
    let lock: Int?
    let speed: Int?
    let time: String?
    let voltage: Int?
    let odomileages: Int?
    let pressureFront: String?
    let pressureRear: String?
    let satelliteNum: Int?
    let sectionTime: String?
    let userCode: String?

    enum CodingKeys: String, CodingKey {
        case address, carCode, latitude, longitude, lock, speed, time
        case voltage, odomileages, pressureFront, pressureRear
        case satelliteNum, sectionTime, userCode
    }
}

// MARK: - 静态资源路径

struct FileBaseUrl: Decodable {
    let avatarPath: String?
    let basePath: String?
    let firmwarePath: String?
    let imagePath: String?
    let pdfPath: String?
}

// MARK: - 登录

struct LoginRequest: Encodable {
    let phone: String
    let password: String   // RSA 加密后的 Base64
}

struct LoginResponse: Decodable {
    let token: String?
    let userCode: String?

    enum CodingKeys: String, CodingKey {
        case token = "x-token"
        case userCode
    }
}

// MARK: - 公告（深度补全，逆向报告 13.2）

struct Announcement: Decodable, Identifiable {
    let id = UUID()
    let title: String?
    let body: String?
    let content: String?
    let callout: String?
    let confirm: String?
    let groupCode: String?
    let scanInstruction: String?
    let doNotShowAgain: Bool?

    enum CodingKeys: String, CodingKey {
        case title, body, content, callout, confirm
        case groupCode, scanInstruction, doNotShowAgain
    }
}

struct NoticeList: Decodable {
    let notices: [Announcement]?
}

// MARK: - 报警记录（深度补全，逆向报告 13.3）

struct AlarmRecord: Decodable, Identifiable {
    let id = UUID()
    let type: String?
    let message: String?
    let time: String?
    let alarm: String?

    enum CodingKeys: String, CodingKey {
        case type, message, time, alarm
    }
}

// MARK: - 授权历史（深度补全，逆向报告 13.1）

struct AuthHistory: Decodable, Identifiable {
    let id = UUID()
    let byUserCode: String?
    let action: String?
    let time: String?

    enum CodingKeys: String, CodingKey {
        case byUserCode, action, time
    }
}
