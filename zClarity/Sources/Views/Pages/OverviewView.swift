//
//  OverviewView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct OverviewView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 系统摘要卡片
                SystemSummaryCard()

                // 关键指标卡片
                HStack(spacing: 16) {
                    MetricCard(
                        title: "CPU 使用率",
                        value: FormatUtils.formatPercentage(systemMonitor.cpuData.totalUsage, decimals: 0),
                        subtitle: "\(systemMonitor.cpuData.coreCount) 核心",
                        icon: "cpu",
                        color: .techBlue
                    )

                    MetricCard(
                        title: "内存使用",
                        value: FormatUtils.formatMemory(systemMonitor.memoryData.used),
                        subtitle: "总量 \(FormatUtils.formatMemory(systemMonitor.memoryData.total))",
                        icon: "memorychip",
                        color: .elegantPurple
                    )

                    MetricCard(
                        title: "磁盘使用",
                        value: diskUsageText,
                        subtitle: diskSubtitle,
                        icon: "internaldrive",
                        color: diskColor
                    )
                }

                // 快速图表
                HStack(spacing: 16) {
                    QuickChartCard(
                        title: "CPU 历史",
                        data: systemMonitor.getCPUHistory(last: 60),
                        color: .techBlue
                    )

                    QuickChartCard(
                        title: "内存历史",
                        data: systemMonitor.getMemoryHistory(last: 60),
                        color: .elegantPurple
                    )
                }
            }
            .padding(20)
        }
    }

    // MARK: - Computed Properties

    private var cpuColor: Color {
        let usage = systemMonitor.cpuData.totalUsage
        if usage < 60 { return .green }
        if usage < 80 { return .yellow }
        return .red
    }

    private var memoryColor: Color {
        let percentage = systemMonitor.memoryData.usagePercentage
        if percentage < 60 { return .green }
        if percentage < 80 { return .yellow }
        return .red
    }

    private var diskColor: Color {
        guard let mainDisk = systemMonitor.diskData.first else { return .gray }
        let percentage = mainDisk.usagePercentage
        if percentage < 70 { return .green }
        if percentage < 85 { return .yellow }
        return .red
    }

    private var diskUsageText: String {
        guard let mainDisk = systemMonitor.diskData.first else { return "N/A" }
        return FormatUtils.formatMemory(mainDisk.used)
    }

    private var diskSubtitle: String {
        guard let mainDisk = systemMonitor.diskData.first else { return "" }
        return "总量 \(FormatUtils.formatMemory(mainDisk.total))"
    }
}

// MARK: - 系统摘要卡片

struct SystemSummaryCard: View {
    var body: some View {
        InfoCard(title: "系统信息", icon: "desktopcomputer") {
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                GridRow {
                    Text("主机名称")
                        .foregroundColor(.secondary)
                    Text(Host.current().localizedName ?? "Unknown")
                }

                GridRow {
                    Text("系统版本")
                        .foregroundColor(.secondary)
                    Text(ProcessInfo.processInfo.operatingSystemVersionString)
                }

                GridRow {
                    Text("运行时间")
                        .foregroundColor(.secondary)
                    Text(FormatUtils.formatUptime(ProcessInfo.processInfo.systemUptime))
                }

                GridRow {
                    Text("处理器")
                        .foregroundColor(.secondary)
                    Text("\(ProcessInfo.processInfo.processorCount) 核心")
                }
            }
        }
    }
}

// MARK: - 快速图表卡片

struct QuickChartCard: View {
    let title: String
    let data: [DataPoint]
    let color: Color

    var body: some View {
        InfoCard(title: title) {
            if data.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
            } else {
                LineChartView(
                    data: data,
                    title: "",
                    color: color,
                    showGradient: true,
                    maxDataPoints: 60
                )
            }
        }
    }
}

// MARK: - 迷你折线图

struct MiniLineChart: View {
    let data: [DataPoint]
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            let maxValue = data.map { $0.value }.max() ?? 100
            let minValue = data.map { $0.value }.min() ?? 0
            let range = maxValue - minValue

            Path { path in
                guard !data.isEmpty else { return }

                let width = geometry.size.width
                let height = geometry.size.height
                let stepX = width / CGFloat(max(data.count - 1, 1))

                for (index, point) in data.enumerated() {
                    let x = CGFloat(index) * stepX
                    let normalizedValue = range > 0 ? (point.value - minValue) / range : 0.5
                    let y = height - (CGFloat(normalizedValue) * height)

                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(color, lineWidth: 2)
        }
    }
}

#Preview {
    OverviewView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
