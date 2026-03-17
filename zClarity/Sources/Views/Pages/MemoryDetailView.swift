//
//  MemoryDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct MemoryDetailView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 顶部指标卡片
                HStack(spacing: 16) {
                    MetricCard(
                        title: "已使用",
                        value: FormatUtils.formatMemory(systemMonitor.memoryData.used),
                        subtitle: FormatUtils.formatPercentage(systemMonitor.memoryData.usagePercentage),
                        icon: "memorychip",
                        color: memoryColor
                    )

                    MetricCard(
                        title: "可用",
                        value: FormatUtils.formatMemory(systemMonitor.memoryData.free),
                        icon: "checkmark.circle.fill",
                        color: .green
                    )

                    MetricCard(
                        title: "总量",
                        value: FormatUtils.formatMemory(systemMonitor.memoryData.total),
                        icon: "square.stack.3d.up.fill",
                        color: .blue
                    )

                    MetricCard(
                        title: "压力",
                        value: systemMonitor.memoryData.pressure.rawValue,
                        icon: "gauge",
                        color: pressureColor
                    )
                }

                // 内存历史图表
                InfoCard(title: "内存使用历史", icon: "chart.xyaxis.line") {
                    if systemMonitor.getMemoryHistory().isEmpty {
                        Text("正在收集数据...")
                            .foregroundColor(.secondary)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                    } else {
                        LineChartView(
                            data: systemMonitor.getMemoryHistory(),
                            title: "",
                            color: .green,
                            showGradient: true,
                            maxDataPoints: 120
                        )
                    }
                }

                // 内存详情
                InfoCard(title: "内存详情", icon: "info.circle") {
                    Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                        GridRow {
                            Text("活跃")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(FormatUtils.formatMemory(systemMonitor.memoryData.active))
                        }

                        GridRow {
                            Text("非活跃")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(FormatUtils.formatMemory(systemMonitor.memoryData.inactive))
                        }

                        GridRow {
                            Text("联动")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(FormatUtils.formatMemory(systemMonitor.memoryData.wired))
                        }

                        GridRow {
                            Text("已压缩")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(FormatUtils.formatMemory(systemMonitor.memoryData.compressed))
                        }

                        if systemMonitor.memoryData.swapUsed > 0 {
                            Divider()

                            GridRow {
                                Text("交换区使用")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(FormatUtils.formatMemory(systemMonitor.memoryData.swapUsed))
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private var memoryColor: Color {
        let percentage = systemMonitor.memoryData.usagePercentage
        if percentage < 60 { return .green }
        if percentage < 80 { return .yellow }
        return .red
    }

    private var pressureColor: Color {
        switch systemMonitor.memoryData.pressure {
        case .normal: return .green
        case .warning: return .yellow
        case .critical: return .red
        }
    }
}

#Preview {
    MemoryDetailView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
