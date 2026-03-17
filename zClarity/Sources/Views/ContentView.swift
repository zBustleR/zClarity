//
//  ContentView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @EnvironmentObject var themeManager: ThemeManager
    @State private var selectedNavigation: NavigationItem = .overview
    @State private var isSidebarCollapsed = false

    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            SidebarView(
                selectedItem: $selectedNavigation,
                isCollapsed: $isSidebarCollapsed
            )
            .frame(minWidth: isSidebarCollapsed ? 60 : 200)
        } detail: {
            DetailView(selectedItem: selectedNavigation)
        }
        .navigationSplitViewStyle(.balanced)
        .background(themeManager.colors.background)
    }
}

// MARK: - 导航项枚举

enum NavigationItem: String, CaseIterable, Identifiable {
    case overview = "概览"
    case system = "系统资源"
    case network = "网络"
    case processes = "进程"
    case hardware = "硬件"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .overview: return "chart.bar.fill"
        case .system: return "cpu"
        case .network: return "network"
        case .processes: return "list.bullet.rectangle"
        case .hardware: return "battery.100"
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
