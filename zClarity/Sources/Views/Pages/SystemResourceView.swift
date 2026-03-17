import SwiftUI

struct SystemResourceView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // CPU 模块
                cpuSection

                // 内存模块
                memorySection

                // 磁盘模块
                diskSection
            }
            .padding(20)
        }
    }

    // MARK: - CPU 模块
    private var cpuSection: some View {
        InfoCard(title: "CPU", icon: "cpu") {
            VStack(spacing: 16) {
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
                }

                if !systemMonitor.getCPUHistory().isEmpty {
                    LineChartView(
                        data: systemMonitor.getCPUHistory(),
                        title: "",
                        color: .blue,
                        showGradient: true,
                        maxDataPoints: 120
                    )
                }
            }
        }
    }

    // MARK: - 内存模块
    private var memorySection: some View {
        InfoCard(title: "内存", icon: "memorychip") {
            VStack(spacing: 16) {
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
                }

                if !systemMonitor.getMemoryHistory().isEmpty {
                    LineChartView(
                        data: systemMonitor.getMemoryHistory(),
                        title: "",
                        color: .green,
                        showGradient: true,
                        maxDataPoints: 120
                    )
                }
            }
        }
    }

    // MARK: - 磁盘模块
    private var diskSection: some View {
        InfoCard(title: "磁盘", icon: "internaldrive") {
            VStack(spacing: 12) {
                ForEach(systemMonitor.diskData) { disk in
                    VStack(spacing: 8) {
                        HStack {
                            Text(disk.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Text(FormatUtils.formatPercentage(disk.usagePercentage))
                                .font(.subheadline)
                                .foregroundColor(diskColor(disk.usagePercentage))
                        }
                        ProgressView(value: disk.usagePercentage, total: 100)
                            .tint(diskColor(disk.usagePercentage))
                        HStack {
                            Text("已使用: \(FormatUtils.formatMemory(disk.used))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("可用: \(FormatUtils.formatMemory(disk.free))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }
            }
        }
    }

    private var memoryColor: Color {
        let pct = systemMonitor.memoryData.usagePercentage
        if pct < 60 { return .green }
        if pct < 80 { return .yellow }
        return .red
    }

    private func diskColor(_ pct: Double) -> Color {
        if pct < 70 { return .green }
        if pct < 85 { return .yellow }
        return .red
    }
}
