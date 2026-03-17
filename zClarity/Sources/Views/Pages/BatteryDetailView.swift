import SwiftUI

// MARK: - 电池详情视图
struct BatteryDetailView: View {
    @StateObject private var batteryMonitor = BatteryMonitor.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if !batteryMonitor.batteryInfo.isPresent {
                    noBatteryView
                } else {
                    batteryStatusCard
                    batteryMetricsGrid
                    batteryHealthCard
                }
            }
            .padding(20)
        }
        .onAppear { batteryMonitor.startMonitoring() }
        .onDisappear { batteryMonitor.stopMonitoring() }
    }

    // 无电池视图
    private var noBatteryView: some View {
        VStack(spacing: 16) {
            Image(systemName: "powerplug.fill")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text("未检测到电池")
                .font(.title3)
                .fontWeight(.semibold)
            Text("此设备可能是台式机或电池未正确连接")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 80)
    }

    // 电池状态卡片
    private var batteryStatusCard: some View {
        let battery = batteryMonitor.batteryInfo
        return InfoCard(title: "电池状态", icon: batteryIcon) {
            VStack(alignment: .leading, spacing: 12) {
                // 百分比 + 状态（左对齐）
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(Int(battery.percentage))%")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .foregroundColor(batteryColor)
                    Text(batteryStatusText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    // 刷新按钮
                    Button {
                        batteryMonitor.refresh()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 13))
                    }
                    .buttonStyle(.borderless)
                }

                // 进度条
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(batteryColor)
                            .frame(width: geo.size.width * battery.percentage / 100, height: 8)
                    }
                }
                .frame(height: 8)

                // 剩余时间
                if battery.timeRemaining > 0 {
                    Text(timeRemainingText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    // 指标网格：只显示循环次数
    private var batteryMetricsGrid: some View {
        let battery = batteryMonitor.batteryInfo
        return HStack {
            MetricCard(
                title: "循环次数",
                value: "\(battery.cycleCount) 次",
                icon: "arrow.triangle.2.circlepath",
                color: .orange
            )
            Spacer()
        }
    }

    // 电池健康卡片
    private var batteryHealthCard: some View {
        let battery = batteryMonitor.batteryInfo
        return InfoCard(title: "电池健康", icon: "heart.fill") {
            VStack(spacing: 12) {
                // 健康度进度条
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("健康度")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(String(format: "%.1f%%", battery.healthPercentage))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(healthColor)
                    }
                    ProgressView(value: min(battery.healthPercentage, 100), total: 100)
                        .tint(healthColor)
                }

                Divider()

                HStack {
                    Text("状态")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(healthLabel)
                        .fontWeight(.semibold)
                        .foregroundColor(healthColor)
                }
                .font(.subheadline)

                if battery.health == .replace || battery.health == .poor {
                    Text("电池健康度较低，建议尽快更换电池")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    // MARK: - Computed

    private var batteryIcon: String {
        let b = batteryMonitor.batteryInfo
        if b.isCharging { return "battery.100.bolt" }
        if b.percentage > 75 { return "battery.100" }
        if b.percentage > 50 { return "battery.75" }
        if b.percentage > 25 { return "battery.50" }
        return "battery.25"
    }

    private var batteryColor: Color {
        let b = batteryMonitor.batteryInfo
        if b.isCharging { return .green }
        if b.percentage > 20 { return .blue }
        return .red
    }

    private var batteryStatusText: String {
        let b = batteryMonitor.batteryInfo
        if b.isFullyCharged { return "已充满" }
        if b.isCharging { return "正在充电" }
        return "使用电池"
    }

    private var timeRemainingText: String {
        let mins = batteryMonitor.batteryInfo.timeRemaining
        let h = mins / 60, m = mins % 60
        return batteryMonitor.batteryInfo.isCharging
            ? "充满还需 \(h)小时\(m)分钟"
            : "剩余时间 \(h)小时\(m)分钟"
    }

    private var healthColor: Color {
        switch batteryMonitor.batteryInfo.health {
        case .good: return .green
        case .fair: return .yellow
        case .poor: return .orange
        case .replace: return .red
        case .unknown: return .secondary
        }
    }

    private var healthLabel: String {
        switch batteryMonitor.batteryInfo.health {
        case .good: return "良好"
        case .fair: return "一般"
        case .poor: return "较差"
        case .replace: return "需要更换"
        case .unknown: return "未知"
        }
    }
}

#Preview {
    BatteryDetailView()
        .frame(width: 1000, height: 700)
}

