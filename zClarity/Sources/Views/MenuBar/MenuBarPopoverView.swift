//
//  MenuBarPopoverView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct MenuBarPopoverView: View {
    @EnvironmentObject var systemMonitor: SystemMonitor
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(spacing: 12) {
            // CPU 卡片
            MenuBarCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "cpu")
                            .font(.system(size: 16))
                            .foregroundColor(.primary)
                        Text("CPU")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary)
                        Spacer()
                        if let temp = systemMonitor.sensorData.cpuTemperature {
                            Text(String(format: "%.1f°C", temp))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.techBlue)
                        }
                    }

                    // CPU 图表
                    MiniChartView(
                        dataPoints: systemMonitor.getCPUHistory(last: 30),
                        color: .techBlue
                    )
                    .frame(height: 40)

                    // 用户、系统、闲置
                    HStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.techBlue)
                                    .frame(width: 8, height: 8)
                                Text("用户")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Text(FormatUtils.formatPercentage(systemMonitor.cpuData.userUsage, decimals: 0))
                                .font(.system(size: 11))
                                .foregroundColor(.primary)
                        }

                        Spacer()

                        VStack(alignment: .center, spacing: 2) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.elegantPurple)
                                    .frame(width: 8, height: 8)
                                Text("系统")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Text(FormatUtils.formatPercentage(systemMonitor.cpuData.systemUsage, decimals: 0))
                                .font(.system(size: 11))
                                .foregroundColor(.primary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.gray)
                                    .frame(width: 8, height: 8)
                                Text("闲置")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Text(FormatUtils.formatPercentage(systemMonitor.cpuData.idleUsage, decimals: 0))
                                .font(.system(size: 11))
                                .foregroundColor(.primary)
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                // 磁盘卡片
                MenuBarCard {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "internaldrive")
                                .font(.system(size: 14))
                                .foregroundColor(.primary)
                            Text("磁盘")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.primary)
                            Spacer()
                        }

                        // 拆分成两行显示
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 3) {
                                Text("可用:")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                                Text(FormatUtils.formatMemory(totalDiskFree))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.primary)
                            }

                            HStack(spacing: 3) {
                                Text("共:")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                                Text(FormatUtils.formatMemory(totalDiskCapacity))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                        }

                        // 进度条
                        ProgressBar(value: totalDiskUsagePercentage / 100.0)
                    }
                }

                // 内存卡片
                MenuBarCard {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "memorychip")
                                .font(.system(size: 14))
                                .foregroundColor(.primary)
                            Text("RAM")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.primary)
                            Spacer()
                        }

                        // 拆分成两行显示
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 3) {
                                Text("可用:")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                                Text(FormatUtils.formatMemory(systemMonitor.memoryData.free))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.primary)
                            }

                            HStack(spacing: 3) {
                                Text("共:")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                                Text(FormatUtils.formatMemory(systemMonitor.memoryData.total))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                        }

                        // 进度条
                        ProgressBar(value: systemMonitor.memoryData.usagePercentage / 100.0)
                    }
                }
            }

            // 网络卡片
            MenuBarCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "network")
                            .font(.system(size: 16))
                            .foregroundColor(.primary)
                        Text("INTERNET")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary)
                        Spacer()
                    }

                    // 上传和下载 - 两端展示
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Text(FormatUtils.formatSpeed(systemMonitor.networkData.downloadSpeed))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.primary)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Text(FormatUtils.formatSpeed(systemMonitor.networkData.uploadSpeed))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                    }

                    if let primaryIP = primaryIPAddress {
                        HStack(spacing: 4) {
                            Image(systemName: "network.badge.shield.half.filled")
                                .font(.system(size: 12))
                                .foregroundColor(.techBlue)
                            Text(primaryIP)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.techBlue)
                        }
                    }
                }
            }

            // 底部信息栏 - 左侧开机时长，右侧省略号菜单
            HStack {
                // 左侧：开机时长
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Text(FormatUtils.formatUptime(ProcessInfo.processInfo.systemUptime))
                        .font(.system(size: 11))
                        .foregroundColor(.primary)
                }

                Spacer()

                // 右侧：省略号菜单
                Menu {
                    Button("打开主窗口") {
                        if let existing = NSApp.windows.first(where: { $0.identifier?.rawValue == "main" || ($0.isVisible && $0.canBecomeMain) }) {
                            existing.makeKeyAndOrderFront(nil)
                            NSApp.activate(ignoringOtherApps: true)
                        } else {
                            openWindow(id: "main")
                            NSApp.activate(ignoringOtherApps: true)
                        }
                    }

                    Divider()

                    Button("退出", role: .destructive) {
                        NSApplication.shared.terminate(nil)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
            }
            .padding(.top, 4)
        }
        .padding(12)
        .frame(width: 380)
        .background(
            ZStack {
                // 科技蓝紫渐变背景
                LinearGradient(
                    colors: [
                        Color.techBlue.opacity(0.15),
                        Color.elegantPurple.opacity(0.15),
                        Color.darkBg2.opacity(0.2)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // 亚克力毛玻璃效果
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            }
        )
    }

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
        let percentage = totalDiskUsagePercentage
        if percentage < 70 { return .green }
        if percentage < 85 { return .yellow }
        return .red
    }

    // 磁盘总容量计算
    private var totalDiskCapacity: UInt64 {
        systemMonitor.diskData.reduce(0) { $0 + $1.total }
    }

    private var totalDiskUsed: UInt64 {
        systemMonitor.diskData.reduce(0) { $0 + $1.used }
    }

    private var totalDiskFree: UInt64 {
        systemMonitor.diskData.reduce(0) { $0 + $1.free }
    }

    private var totalDiskUsagePercentage: Double {
        guard totalDiskCapacity > 0 else { return 0 }
        return Double(totalDiskUsed) / Double(totalDiskCapacity) * 100
    }

    private var totalDiskFreePercentage: Double {
        guard totalDiskCapacity > 0 else { return 0 }
        return Double(totalDiskFree) / Double(totalDiskCapacity) * 100
    }

    // 获取主要 IP 地址（优先 en0）
    private var primaryIPAddress: String? {
        // 优先返回 en0 (Wi-Fi) 或 en1 (以太网)
        if let wifiInterface = systemMonitor.networkData.interfaces.first(where: { $0.name == "en0" }),
           let ip = wifiInterface.ipAddress {
            return ip
        }
        if let ethInterface = systemMonitor.networkData.interfaces.first(where: { $0.name == "en1" }),
           let ip = ethInterface.ipAddress {
            return ip
        }
        // 返回第一个有效的 IP
        return systemMonitor.networkData.interfaces.first?.ipAddress
    }
}

// MARK: - 卡片容器
struct MenuBarCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.cardLight)
                    .shadow(color: Color.techBlue.opacity(0.1), radius: 4, x: 0, y: 2)
            )
    }
}

// MARK: - 进度条
struct ProgressBar: View {
    let value: Double // 0.0 - 1.0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // 背景
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 6)

                // 进度
                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            colors: [Color.techBlue, Color.elegantPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * min(max(value, 0), 1), height: 6)
            }
        }
        .frame(height: 6)
    }
}

#Preview {
    MenuBarPopoverView()
        .environmentObject(SystemMonitor.shared)
}
