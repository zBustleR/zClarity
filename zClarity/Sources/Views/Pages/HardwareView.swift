import SwiftUI

struct HardwareView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @StateObject private var batteryMonitor = BatteryMonitor.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 传感器模块
                sensorsSection

                // 电池模块
                batterySection
            }
            .padding(20)
        }
        .onAppear { batteryMonitor.startMonitoring() }
        .onDisappear { batteryMonitor.stopMonitoring() }
    }

    // MARK: - 传感器模块
    private var sensorsSection: some View {
        InfoCard(title: "传感器", icon: "thermometer") {
            VStack(spacing: 12) {
                if let cpuTemp = systemMonitor.sensorData.cpuTemperature {
                    HStack {
                        Image(systemName: "thermometer")
                            .foregroundColor(tempColor(cpuTemp))
                        Text("CPU 温度")
                            .font(.subheadline)
                        Spacer()
                        Text(FormatUtils.formatTemperature(cpuTemp))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(tempColor(cpuTemp))
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }

                if let fanSpeed = systemMonitor.sensorData.fanSpeed {
                    HStack {
                        Image(systemName: "fan")
                            .foregroundColor(.blue)
                        Text("风扇转速")
                            .font(.subheadline)
                        Spacer()
                        Text("\(fanSpeed) RPM")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(8)
                }
            }
        }
    }

    // MARK: - 电池模块
    private var batterySection: some View {
        Group {
            if !batteryMonitor.batteryInfo.isPresent {
                InfoCard(title: "电池", icon: "battery.100") {
                    Text("未检测到电池")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            } else {
                InfoCard(title: "电池", icon: batteryIcon) {
                    VStack(spacing: 12) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(Int(batteryMonitor.batteryInfo.percentage))%")
                                .font(.system(size: 28, weight: .semibold, design: .rounded))
                                .foregroundColor(batteryColor)
                            Text(batteryStatusText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Spacer()
                            Button {
                                batteryMonitor.refresh()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 13))
                            }
                            .buttonStyle(.borderless)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 8)
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(batteryColor)
                                    .frame(width: geo.size.width * batteryMonitor.batteryInfo.percentage / 100, height: 8)
                            }
                        }
                        .frame(height: 8)

                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("循环次数")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(batteryMonitor.batteryInfo.cycleCount) 次")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("健康度")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(String(format: "%.1f%%", batteryMonitor.batteryInfo.healthPercentage))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(healthColor)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
            }
        }
    }

    private func tempColor(_ temp: Double) -> Color {
        if temp < 50 { return .green }
        if temp < 70 { return .yellow }
        if temp < 85 { return .orange }
        return .red
    }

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

    private var healthColor: Color {
        let h = batteryMonitor.batteryInfo.healthPercentage
        if h >= 80 { return .green }
        if h >= 60 { return .yellow }
        if h >= 40 { return .orange }
        return .red
    }
}
