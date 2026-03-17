//
//  NetworkDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct NetworkDetailView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 顶部指标卡片
                HStack(spacing: 16) {
                    MetricCard(
                        title: "下载速度",
                        value: FormatUtils.formatSpeed(systemMonitor.networkData.downloadSpeed),
                        icon: "arrow.down.circle.fill",
                        color: .blue
                    )

                    MetricCard(
                        title: "上传速度",
                        value: FormatUtils.formatSpeed(systemMonitor.networkData.uploadSpeed),
                        icon: "arrow.up.circle.fill",
                        color: .green
                    )

                    MetricCard(
                        title: "总下载",
                        value: FormatUtils.formatMemory(systemMonitor.networkData.totalDownloaded),
                        icon: "arrow.down.to.line",
                        color: .purple
                    )

                    MetricCard(
                        title: "总上传",
                        value: FormatUtils.formatMemory(systemMonitor.networkData.totalUploaded),
                        icon: "arrow.up.to.line",
                        color: .orange
                    )
                }

                // 网络流量图表
                InfoCard(title: "网络流量历史", icon: "chart.xyaxis.line") {
                    if systemMonitor.getNetworkDownloadHistory().isEmpty {
                        Text("正在收集数据...")
                            .foregroundColor(.secondary)
                            .frame(height: 200)
                            .frame(maxWidth: .infinity)
                    } else {
                        MultiLineChartView(
                            series: [
                                ChartSeries(
                                    name: "下载",
                                    data: systemMonitor.getNetworkDownloadHistory(),
                                    color: .blue
                                ),
                                ChartSeries(
                                    name: "上传",
                                    data: systemMonitor.getNetworkUploadHistory(),
                                    color: .green
                                )
                            ],
                            title: ""
                        )
                    }
                }

                // 网络接口列表
                InfoCard(title: "网络接口", icon: "network") {
                    if systemMonitor.networkData.interfaces.isEmpty {
                        Text("未检测到活跃的网络接口")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        VStack(spacing: 12) {
                            ForEach(systemMonitor.networkData.interfaces) { interface in
                                NetworkInterfaceRow(interface: interface)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }
}

struct NetworkInterfaceRow: View {
    let interface: NetworkInterface

    var body: some View {
        HStack {
            Image(systemName: interface.isActive ? "wifi" : "wifi.slash")
                .foregroundColor(interface.isActive ? .green : .gray)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(interface.name)
                    .font(.headline)

                if let ip = interface.ipAddress {
                    Text("IP: \(ip)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if interface.isActive {
                Text("活跃")
                    .font(.caption)
                    .foregroundColor(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

#Preview {
    NetworkDetailView()
        .environmentObject(SystemMonitor.shared)
        .frame(width: 1000, height: 700)
}
