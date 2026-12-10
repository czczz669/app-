# 打包 & 出 IPA 指南

目标：把复刻版或改好的包变成可用「全能签」自签安装的 IPA。

## 路线对比

| 路线 | 需 Mac | 产物 | 适用 |
|------|--------|------|------|
| A. 复刻源码编译 | ✅ 需要 | 全新 App | 长期维护、持续加功能 |
| B. 原包注入加功能 | ❌ 可 Windows | 原 App + 新功能 | 快速出成品、保留原版全部功能 |
| C. 原包改资源 | ❌ 可 Windows | 改界面/文案 | 只改 index.html / 配置 / 图标 |

---

## 路线 A：复刻源码编译（Mac）

```bash
# 1. 安装 xcodegen
brew install xcodegen

# 2. 生成 Xcode 工程
cd MyZontesClone
xcodegen generate

# 3. 编译 + 打包（无签名，导出后可自签）
xcodebuild -project MyZontesClone.xcodeproj \
  -scheme MyZontes \
  -configuration Release \
  -archivePath build/MyZontes.xcarchive \
  archive

# 4. 从 archive 导出 IPA（选择手动签名 / 不签名）
xcodebuild -exportArchive \
  -archivePath build/MyZontes.xcarchive \
  -exportPath build/ipa \
  -exportOptionsPlist ExportOptions.plist
```

`ExportOptions.plist`（不签名导出，交给全能签）：
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>development</string>
  <key>compileBitcode</key><false/>
  <key>signingStyle</key><string>manual</string>
</dict></plist>
```

---

## 路线 B：原包 dylib 注入加功能（可 Windows）

思路：写一个 dylib Hook 原 App 的类/方法，注入主二进制，重签名。

```bash
# 1. 编译 dylib（需 iOS 工具链：Mac Xcode 或 Windows + theos）
#    Hook 示例（Objective-C / Logos）：
#    %hook AppModel
#    - (void)someMethod { %orig; /* 新逻辑 */ }
#    %end

# 2. 注入到主二进制
insert_dylib @executable_path/Frameworks/MyTweak.dylib MyZontes --all-yes

# 3. 重签名（Windows 用 zsign）
zsign -k 证书.p12 -p 密码 -m 描述文件.mobileprovision \
      -o 输出.ipa 输入.app
```

---

## 路线 C：改资源（可 Windows，最简单）

直接改解包目录里的文件，再打包签名：

```bash
# 1. 改 index.html（加按钮/界面/JS 功能）
# 2. 改 Info.plist（加权限/配置）
# 3. 重新打包
cd zontes_unpacked
zip -r ../My-Zontes-mod.ipa Payload/

# 4. 自签（zsign / 全能签）
```

---

## 签名工具（Windows）

### zsign（命令行，推荐）
```
zsign -k cert.p12 -p 密码 -m embedded.mobileprovision -o out.ipa in.ipa
```

### 全能签（图形界面）
直接把 `Payload/*.app` 或 IPA 拖进去，选证书签名导出。

---

## 关键前提

- **证书/描述文件**：需你自己的开发者证书 `.p12` + 描述文件 `.mobileprovision`（全能签可生成/托管）。
- **iOS 安装**：未越狱设备用 AltStore/Sideloadly/TrollStore 或全能签侧载，注意签名有效期（个人证书 7 天，企业/UDID 注册证书更长）。
- **Bundle ID 冲突**：改包若保留 `com.qaqwq.yifangriding`，需该 Bundle ID 在你的证书覆盖范围内；否则改 Info.plist 的 `CFBundleIdentifier`。
