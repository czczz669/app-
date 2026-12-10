// MyZontesClone/MyZontes/Theme/ZTTheme.swift
// 复刻自 index.html 原型 V4 的 Tesla Obsidian 深色主题
import SwiftUI

// MARK: - 颜色

enum ZT {
    // 深色主题（默认）
    static let bg = Color(hex: 0x0B0E14)
    static let stage = Color(hex: 0x111723)
    static let card = Color(hex: 0x151A24)
    static let cardLight = Color(hex: 0x1E2430)
    static let border = Color.white.opacity(0.08)
    static let text = Color(hex: 0xF8FAFC)
    static let sub = Color(hex: 0x8B97AD)
    static let muted = Color(hex: 0x556278)
    static let pill = Color.white.opacity(0.06)
    static let tabbar = Color(hex: 0x0F131B).opacity(0.90)
    static let sliderTrack = Color(hex: 0x181F2C)

    // 强调色
    static let blue = Color(hex: 0x3B82F6)
    static let cyan = Color(hex: 0x22D3EE)
    static let green = Color(hex: 0x10B981)
    static let red = Color(hex: 0xEF4444)
    static let amber = Color(hex: 0xF59E0B)
    static let rose = Color(hex: 0xF43F5E)
    static let indigo = Color(hex: 0x6366F1)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - 通用组件

/// 卡片样式（.p-card）
struct ZTCard<Content: View>: View {
    let padding: CGFloat
    let content: () -> Content

    init(padding: CGFloat = 14, @ViewBuilder content: @escaping () -> Content) {
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ZT.card)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ZT.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

/// 胶囊标签
struct ZTPill: View {
    let text: String
    var color: Color = ZT.sub
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(ZT.pill)
            .clipShape(Capsule())
    }
}

/// 数据指标卡
struct ZTMetric: View {
    let label: String
    let value: String
    let unit: String
    var valueColor: Color = ZT.text
    var body: some View {
        ZTCard(padding: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.system(size: 11)).foregroundColor(ZT.sub)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(value)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(valueColor)
                    Text(unit).font(.system(size: 11)).foregroundColor(ZT.sub)
                }
            }
        }
    }
}

/// 小节标题
struct ZTSectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(ZT.text)
    }
}
