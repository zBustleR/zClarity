//
//  MenuBarIconView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct MenuBarIconView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        HStack(spacing: 6) {
            // CPU
            Image(systemName: "cpu")
                .font(.system(size: 12))
                .foregroundColor(cpuColor)

            // 内存
            Image(systemName: "memorychip")
                .font(.system(size: 12))
                .foregroundColor(memoryColor)

            // 网络
            Image(systemName: "network")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
    }

    private var cpuColor: Color {
        let usage = systemMonitor.cpuData.totalUsage
        if usage < 60 { return .primary }
        if usage < 80 { return .orange }
        return .red
    }

    private var memoryColor: Color {
        let pct = systemMonitor.memoryData.usagePercentage
        if pct < 60 { return .primary }
        if pct < 80 { return .orange }
        return .red
    }
}

#Preview {
    MenuBarIconView()
        .environmentObject(SystemMonitor.shared)
}
