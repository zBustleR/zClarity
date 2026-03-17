//
//  CPUDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct CPUDetailView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 顶部指标卡片
                HStack(spacing: 16) {
                    MetricCard(
                        title: "总体使用率",
                        value: FormatUtils.formatPercentage(systemMonitor.cpuData.totalUsage, decimals: 1),
                        subtitle: "\(systemMonitor.cpuData.coreCount) 核心",
                        icon: "cpu",
                        color: .blue
                    )

                    MetricCard(
                        title: "用户",
                        value: FormatUtils.formatPercentage(systemMonitor.cpuData.userUsage, decimals: 1),
                        icon: "person.fill",
                        color: .green
                    )

                    MetricCard(
                        title: "系统",
                        value: FormatUtils.formatPercentage(systemMonitor.cpuData.systemUsage, decimals: 1),
                        icon: "gearshape.fill",
                        color: .orange
                    )

                    if let freq = systemMonitor.cpuData.frequency {
                        MetricCard(
                            title: "频率",
                            value: FormatUtils.formatFrequency(freq),
                            icon: "waveform",
                            color: .purple
                        )
                    }
                }

                // CPU 历史图表
                InfoCard(title: "CPU 使用历史", icon: "chart.xyaxis.line") {
                    if systemMonitor.getCPUHistory().isEmpty {
                        Text("正在收集数据...")
                            .foregroundColor(.secondary)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                    } else {
                        LineChartView(
                            data: systemMonitor.getCPUHistory(),
                            title: "",
                            color: .blue,
                            showGradient: true,
                            maxDataPoints: 120
                        )
                    }
                }

                // 核心使用率
                InfoCard(title: "核心使用率", icon: "cpu") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(Array(systemMonitor.cpuData.perCoreUsage.enumerated()), id: \.offset) { index, usage in
                            CoreUsageView(coreIndex: index, usage: usage)
                        }
                    }
                }
            }
            .padding(20)
        }
    }
}

struct CoreUsageView: View {
    let coreIndex: Int
    let usage: Double

    var body: some View {
        VStack(spacing: 8) {
            Text("核心 \(coreIndex)")
                .font(.caption)
                .foregroundColor(.secondary)

            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                    .frame(width: 60, height: 60)

                Circle()
                    .trim(from: 0, to: usage / 100)
                    .stroke(progressColor(for: usage), lineWidth: 8)
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(usage))%")
                    .font(.caption)
                    .bold()
            }
        }
    }

    private func progressColor(for value: Double) -> Color {
        if value < 60 { return .green }
        if value < 80 { return .yellow }
        return .red
    }
}

#Preview {
    CPUDetailView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
