// MyZontesClone/MyZontes/Views/FuelView.swift
// 复刻加油记录页（index.html tab-fuel）
import SwiftUI

struct FuelView: View {
    @EnvironmentObject var model: AppModel
    @State private var records: [FuelRecord] = FuelRecord.demo

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack {
                    Text("加油记录").font(.system(size: 20, weight: .bold)).foregroundColor(ZT.text)
                    Spacer()
                    Button {
                        // 记一笔（后续可加输入弹窗）
                    } label: {
                        Text("＋ 记一笔")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(ZT.blue).clipShape(Capsule())
                    }
                }

                // 汇总
                ZTCard(padding: 14) {
                    HStack {
                        stat("百公里油耗", "2.5", "L", ZT.green)
                        Divider().frame(height: 34).background(ZT.border)
                        stat("每公里油费", "0.20", "元")
                        Divider().frame(height: 34).background(ZT.border)
                        stat("累计油费", "236", "元")
                    }
                }

                // 记录列表
                VStack(spacing: 10) {
                    ForEach(records) { r in
                        ZTCard(padding: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text("95#").font(.system(size: 10, weight: .bold)).foregroundColor(ZT.amber)
                                            .padding(.horizontal, 5).padding(.vertical, 2)
                                            .background(ZT.amber.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 4))
                                        Text("¥\(r.cost)").font(.system(size: 15, weight: .bold)).foregroundColor(ZT.text)
                                        Text("\(r.liters)L").font(.system(size: 11)).foregroundColor(ZT.sub)
                                    }
                                    Text(r.detail).font(.system(size: 11)).foregroundColor(ZT.sub)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 3) {
                                    Text(String(format: "%.1f", r.economy)).font(.system(size: 13, weight: .bold)).foregroundColor(ZT.green)
                                    Text("百公里").font(.system(size: 10)).foregroundColor(ZT.muted)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .background(ZT.bg)
    }

    private func stat(_ label: String, _ value: String, _ unit: String, _ color: Color = ZT.text) -> some View {
        VStack(spacing: 3) {
            Text(label).font(.system(size: 10)).foregroundColor(ZT.sub)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundColor(color)
                Text(unit).font(.system(size: 9)).foregroundColor(ZT.sub)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct FuelRecord: Identifiable {
    let id = UUID()
    let cost: String
    let liters: String
    let detail: String
    let economy: Double

    static let demo: [FuelRecord] = [
        FuelRecord(cost: "45", liters: "12.5", detail: "12月8日 · 16:30 · 中石化北滘站 · 13284 km", economy: 2.5),
        FuelRecord(cost: "40", liters: "11.4", detail: "12月1日 · 18:12 · 中石油大良站 · 12890 km", economy: 2.6),
    ]
}
