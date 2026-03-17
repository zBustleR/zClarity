//
//  PreferencesView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct PreferencesView: View {
    @AppStorage("refreshRate") private var refreshRate: Double = 1.0
    @AppStorage("launchAtLogin") private var launchAtLogin: Bool = false

    var body: some View {
        TabView {
            GeneralPreferencesView(
                refreshRate: $refreshRate,
                launchAtLogin: $launchAtLogin
            )
            .tabItem {
                Label("通用", systemImage: "gearshape")
            }

            NotificationPreferencesView()
                .tabItem {
                    Label("通知", systemImage: "bell")
                }

            AppearancePreferencesView()
                .tabItem {
                    Label("外观", systemImage: "paintbrush")
                }
        }
        .frame(width: 500, height: 500)
    }
}

// MARK: - 通用设置

struct GeneralPreferencesView: View {
    @Binding var refreshRate: Double
    @Binding var launchAtLogin: Bool

    var body: some View {
        Form {
            Section("刷新频率") {
                Picker("数据刷新间隔", selection: $refreshRate) {
                    Text("0.5 秒").tag(0.5)
                    Text("1 秒").tag(1.0)
                    Text("2 秒").tag(2.0)
                    Text("5 秒").tag(5.0)
                }
                .pickerStyle(.menu)

                Text("较短的刷新间隔会增加 CPU 占用")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("启动选项") {
                Toggle("开机自动启动", isOn: $launchAtLogin)

                Text("应用将在系统启动时自动运行")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

// MARK: - 通知设置

struct NotificationPreferencesView: View {
    @StateObject private var notificationManager = NotificationManager.shared

    var body: some View {
        Form {
            Section("通知权限") {
                HStack {
                    Text("通知状态:")
                    Spacer()
                    Text(notificationManager.isAuthorized ? "已授权" : "未授权")
                        .foregroundColor(notificationManager.isAuthorized ? .green : .red)
                }

                if !notificationManager.isAuthorized {
                    Button("请求通知权限") {
                        Task {
                            await notificationManager.requestAuthorization()
                        }
                    }
                }

                Toggle("启用通知", isOn: $notificationManager.config.enabled)
                    .onChange(of: notificationManager.config.enabled) { _ in
                        notificationManager.saveConfig()
                    }
            }

            Section("阈值设置") {
                VStack(alignment: .leading, spacing: 5) {
                    Text("CPU 使用率: \(Int(notificationManager.config.cpuThreshold))%")
                    Slider(value: $notificationManager.config.cpuThreshold, in: 50...100, step: 5)
                        .onChange(of: notificationManager.config.cpuThreshold) { _ in
                            notificationManager.saveConfig()
                        }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("内存使用率: \(Int(notificationManager.config.memoryThreshold))%")
                    Slider(value: $notificationManager.config.memoryThreshold, in: 50...100, step: 5)
                        .onChange(of: notificationManager.config.memoryThreshold) { _ in
                            notificationManager.saveConfig()
                        }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("磁盘剩余空间: \(Int(notificationManager.config.diskThreshold))%")
                    Slider(value: $notificationManager.config.diskThreshold, in: 5...50, step: 5)
                        .onChange(of: notificationManager.config.diskThreshold) { _ in
                            notificationManager.saveConfig()
                        }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("电池电量: \(Int(notificationManager.config.batteryThreshold))%")
                    Slider(value: $notificationManager.config.batteryThreshold, in: 10...50, step: 5)
                        .onChange(of: notificationManager.config.batteryThreshold) { _ in
                            notificationManager.saveConfig()
                        }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("温度: \(Int(notificationManager.config.temperatureThreshold))°C")
                    Slider(value: $notificationManager.config.temperatureThreshold, in: 60...100, step: 5)
                        .onChange(of: notificationManager.config.temperatureThreshold) { _ in
                            notificationManager.saveConfig()
                        }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            notificationManager.loadConfig()
        }
    }
}

// MARK: - 外观设置

struct AppearancePreferencesView: View {
    @StateObject private var themeManager = ThemeManager.shared
    @AppStorage("colorScheme") private var colorScheme: String = "system"

    var body: some View {
        Form {
            Section("配色主题") {
                Picker("主题", selection: $themeManager.currentTheme) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.rawValue).tag(theme)
                    }
                }
                .pickerStyle(.radioGroup)
            }

            Section("外观模式") {
                Picker("外观", selection: $colorScheme) {
                    Text("跟随系统").tag("system")
                    Text("浅色模式").tag("light")
                    Text("深色模式").tag("dark")
                }
                .pickerStyle(.radioGroup)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

#Preview {
    PreferencesView()
}
