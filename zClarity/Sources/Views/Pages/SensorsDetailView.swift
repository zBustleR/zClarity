//
//  SensorsDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct SensorsDetailView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 顶部指标卡片
                HStack(spacing: 16) {
                    if let cpuTemp = systemMonitor.sensorData.cpuTemperature {
                        MetricCard(
                            title: "CPU 温度",
                            value: FormatUtils.formatTemperature(cpuTemp),
                            icon: "thermometer",
                            color: temperatureColor(cpuTemp)
                        )
                    }

                    if let gpuTemp = systemMonitor.sensorData.gpuTemperature {
                        MetricCard(
                            title: "GPU 温度",
                            value: FormatUtils.formatTemperature(gpuTemp),
                            icon: "thermometer",
                            color: temperatureColor(gpuTemp)
                        )
                    }

                    if let fanSpeed = systemMonitor.sensorData.fanSpeed {
                        MetricCard(
                            title: "风扇转速",
                            value: "\(fanSpeed) RPM",
                            icon: "fan",
                            color: .blue
                        )
                    }

                    if let power = systemMonitor.sensorData.powerUsage {
                        MetricCard(
                            title: "功耗",
                            value: String(format: "%.1f W", power),
                            icon: "bolt.fill",
                            color: .orange
                        )
                    }
                }

                // 温度历史图表
                InfoCard(title: "CPU 温度历史", icon: "chart.xyaxis.line") {
                    if systemMonitor.getCPUTemperatureHistory().isEmpty {
                        Text("正在收集数据...")
                            .foregroundColor(.secondary)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                    } else {
                        LineChartView(
                            data: systemMonitor.getCPUTemperatureHistory(),
                            title: "",
                            color: .red,
                            showGradient: true,
                            maxDataPoints: 120
                        )
                    }
                }

                // 风扇转速历史
                if !systemMonitor.getFanSpeedHistory().isEmpty {
                    InfoCard(title: "风扇转速历史", icon: "chart.xyaxis.line") {
                        LineChartView(
                            data: systemMonitor.getFanSpeedHistory(),
                            title: "",
                            color: .blue,
                            showGradient: true,
                            maxDataPoints: 120
                        )
                    }
                }

                // 温度传感器列表
                if !systemMonitor.temperatureSensors.isEmpty {
                    InfoCard(title: "温度传感器", icon: "thermometer") {
                        VStack(spacing: 12) {
                            ForEach(systemMonitor.temperatureSensors) { sensor in
                                TemperatureSensorRow(sensor: sensor)
                            }
                        }
                    }
                }

                // 风扇列表
                if !systemMonitor.fans.isEmpty {
                    InfoCard(title: "风扇", icon: "fan") {
                        VStack(spacing: 12) {
                            ForEach(systemMonitor.fans) { fan in
                                FanRow(fan: fan)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private func temperatureColor(_ temp: Double) -> Color {
        if temp < 50 { return .green }
        if temp < 70 { return .yellow }
        if temp < 85 { return .orange }
        return .red
    }
}

struct TemperatureSensorRow: View {
    let sensor: TemperatureSensor

    var body: some View {
        HStack {
            Image(systemName: "thermometer")
                .foregroundColor(statusColor)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(sensor.name)
                    .font(.headline)

                Text(sensor.status.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(FormatUtils.formatTemperature(sensor.temperature))
                    .font(.headline)
                    .foregroundColor(statusColor)

                ProgressView(value: sensor.percentage, total: 100)
                    .frame(width: 100)
                    .tint(statusColor)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }

    private var statusColor: Color {
        switch sensor.status {
        case .normal: return .green
        case .warm: return .yellow
        case .hot: return .orange
        case .critical: return .red
        }
    }
}

struct FanRow: View {
    let fan: FanInfo

    var body: some View {
        HStack {
            Image(systemName: "fan")
                .foregroundColor(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(fan.name)
                    .font(.headline)

                Text("\(fan.minSpeed) - \(fan.maxSpeed) RPM")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(fan.currentSpeed) RPM")
                    .font(.headline)
                    .foregroundColor(.blue)

                ProgressView(value: fan.percentage, total: 100)
                    .frame(width: 100)
                    .tint(.blue)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

#Preview {
    SensorsDetailView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
