//
//  DiskDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct DiskDetailView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 磁盘列表
                ForEach(systemMonitor.diskData) { disk in
                    DiskCard(disk: disk)
                }

                if systemMonitor.diskData.isEmpty {
                    Text("暂无磁盘信息")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .padding(20)
        }
    }
}

struct DiskCard: View {
    let disk: DiskInfo

    var body: some View {
        InfoCard(title: disk.name, icon: "internaldrive") {
            VStack(spacing: 16) {
                // 使用率进度条
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("已使用")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(FormatUtils.formatPercentage(disk.usagePercentage))
                            .font(.headline)
                            .foregroundColor(usageColor)
                    }

                    ProgressView(value: disk.usagePercentage, total: 100)
                        .tint(usageColor)
                }

                Divider()

                // 详细信息
                Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                    GridRow {
                        Text("挂载点")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(disk.mountPoint)
                    }

                    GridRow {
                        Text("文件系统")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(disk.fileSystem)
                    }

                    GridRow {
                        Text("总容量")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(FormatUtils.formatMemory(disk.total))
                    }

                    GridRow {
                        Text("已使用")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(FormatUtils.formatMemory(disk.used))
                    }

                    GridRow {
                        Text("可用")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(FormatUtils.formatMemory(disk.free))
                            .foregroundColor(.green)
                    }
                }
            }
        }
    }

    private var usageColor: Color {
        if disk.usagePercentage < 70 { return .green }
        if disk.usagePercentage < 85 { return .yellow }
        return .red
    }
}

#Preview {
    DiskDetailView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
