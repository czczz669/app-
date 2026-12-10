# MyZontes Clone（复刻版）

基于 `My-Zontes-0.3.2-1-AppStore.ipa` 逆向还原的 SwiftUI 复刻骨架，可登录、拉取车辆/车况/授权/轨迹数据，预留了加功能扩展点。

## 目录结构

```
MyZontesClone/
├── MyZontes/
│   ├── MyZontesApp.swift          # 入口
│   ├── AppModel.swift             # 全局状态（车辆/车况/授权）
│   ├── Info.plist                 # 权限/配置
│   ├── Models/
│   │   ├── Models.swift           # 数据模型（对齐后端 JSON）
│   │   └── ControlModel.swift     # 控制模型 + 日志
│   ├── Networking/
│   │   ├── APIClient.swift        # API 客户端（x-token 鉴权）
│   │   ├── AuthManager.swift      # 认证 + Keychain 存 token
│   │   └── Crypto.swift           # RSA(PKCS1) + AES 混合加密
│   ├── BLE/
│   │   └── VehicleBLE.swift       # 蓝牙 PKE（NUS 串口）
│   ├── Projection/                # ★ 投屏模块（替换 ZontesProjectionKit）
│   │   ├── ProjectionManager.swift   # 投屏统一入口
│   │   ├── ProjectionProtocol.swift  # RTSP 风格协议 + IAP2 数据包
│   │   ├── DirectAccessoryTransport.swift # 附件传输（ACCTransportClient）
│   │   ├── H264Surface.swift         # H264 渲染
│   │   ├── EasyConnDiscovery.swift   # mDNS 发现
│   │   └── Resources/               # 证书 + EC 私钥（来自 DaxianPlay）
│   └── Views/
│       ├── LoginView.swift        # 登录
│       ├── HomeView.swift         # 首页
│       ├── ControlView.swift      # 控制面板
│       ├── TripView.swift         # 历史轨迹
│       └── SettingsView.swift     # 设置
└── README.md
```

## 编译打包

1. **Mac + Xcode 15+**：新建 iOS App 项目，Bundle ID 填自己的（如 `com.you.zontes`），把 `MyZontes/` 下的 `.swift` 文件拖进工程，`Info.plist` 合并进去。
2. `Product → Archive` → 导出 IPA。
3. 用「全能签」或 AltStore/TrollStore 自签安装。

## 加功能扩展点

- **加新接口**：在 `APIClient.swift` 里加方法（复用 `get()` 即可）。
- **加新页面**：在 `Views/` 加 SwiftUI View，从 `HomeView` 的 `Section` 加入口。
- **加控制指令**：控制类接口需实测抓包后补 URL 与参数，走 `/pkeapp/gx/pke/` 前缀 + `x-token`。
- **加自动化/脚本控制**：在 `AppModel` 加定时任务或触发逻辑。

## 关键待确认项（需真机/抓包实测）

1. **AES 协议细节**：`Crypto.swift` 里 AES key/IV 的传输与拼接方式是按 CommonCrypto + MSBOX 惯例推断的，后端实际格式需抓一次登录包核对（key 是否 RSA 加密后放 `x-mgs-encryption`，业务体是否 `iv+cipher` 再 Base64）。
2. **登录接口确切路径**：`com.tayo.msbox.login` 是 operation 名，POST 的完整 URL 需抓包确认。
3. **控制类接口**：解锁/寻车/鸣笛等端点未在字符串中硬编码，需实机操作抓包。

## 逆向依据

- `MyZontes_逆向还原报告.md` — 完整还原文档
- `zontes_public_key.b64` — 提取的 RSA 公钥
- `zontes_strings.txt` — 7457 个字符串清单
- `zontes_unpacked/` — 解包产物
