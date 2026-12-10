// MyZontesClone/MyZontes/Views/MainTabView.swift
// 底部 4 Tab 容器（控车/行程/加油记录/我的）
import SwiftUI

struct MainTabView: View {
    @State private var selected = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            ZT.bg.ignoresSafeArea()

            Group {
                switch selected {
                case 0: ControlView()
                case 1: TripView()
                case 2: FuelView()
                case 3: MineView()
                default: ControlView()
                }
            }
            .padding(.bottom, 84)

            tabBar
        }
        .preferredColorScheme(.dark)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "控车", "bolt.fill")
            tabButton(1, "行程", "map.fill")
            tabButton(2, "加油记录", "fuelpump.fill")
            tabButton(3, "我的", "person.fill")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 30)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(ZT.border).frame(height: 1)
        }
    }

    private func tabButton(_ index: Int, _ title: String, _ icon: String) -> some View {
        Button {
            selected = index
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title).font(.system(size: 11, weight: selected == index ? .bold : .medium))
            }
            .foregroundColor(selected == index ? ZT.blue : ZT.sub)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
