//
//  ProcessesDetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct ProcessesDetailView: View {
    @StateObject private var processMonitor = ProcessMonitor.shared
    @State private var selectedProcess: AppProcessInfo?
    @State private var showKillConfirmation = false

    var body: some View {
        VStack(spacing: 0) {
            // 工具栏
            HStack {
                // 搜索框
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("搜索进程...", text: $processMonitor.searchText)
                        .textFieldStyle(.plain)
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .frame(width: 250)

                Spacer()

                // 排序选择器
                Picker("排序", selection: $processMonitor.sortOption) {
                    ForEach(ProcessSortOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 300)

                Spacer()

                // 进程数量
                Text("\(processMonitor.filteredProcesses.count) 个进程")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))

            Divider()

            // 进程列表
            if processMonitor.filteredProcesses.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)

                    Text(processMonitor.searchText.isEmpty ? "正在加载进程..." : "未找到匹配的进程")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Table(processMonitor.filteredProcesses) {
                    TableColumn("PID") { process in
                        Text("\(process.id)")
                            .font(.system(.body, design: .monospaced))
                    }
                    .width(min: 60, max: 80)

                    TableColumn("进程名称") { process in
                        HStack(spacing: 8) {
                            Image(systemName: "app")
                                .foregroundColor(.blue)
                            Text(process.name)
                        }
                    }
                    .width(min: 200)

                    TableColumn("CPU") { process in
                        HStack {
                            Text(String(format: "%.1f%%", process.cpuUsage))
                            Spacer()
                            ProgressView(value: process.cpuUsage, total: 100)
                                .frame(width: 50)
                        }
                    }
                    .width(min: 120, max: 150)

                    TableColumn("内存") { process in
                        Text(FormatUtils.formatMemory(process.memoryUsage))
                    }
                    .width(min: 100, max: 120)

                    TableColumn("线程") { process in
                        Text("\(process.threads)")
                    }
                    .width(min: 60, max: 80)

                    TableColumn("状态") { process in
                        Text(process.state.rawValue)
                            .foregroundColor(stateColor(process.state))
                    }
                    .width(min: 80, max: 100)

                    TableColumn("用户") { process in
                        Text(process.user)
                            .foregroundColor(.secondary)
                    }
                    .width(min: 80, max: 120)
                }
            }
        }
        .onAppear {
            processMonitor.startMonitoring()
        }
        .onDisappear {
            processMonitor.stopMonitoring()
        }
    }

    private func stateColor(_ state: ProcessState) -> Color {
        switch state {
        case .running: return .green
        case .sleeping: return .blue
        case .stopped: return .orange
        case .zombie: return .red
        case .unknown: return .gray
        }
    }
}

#Preview {
    ProcessesDetailView()
        .frame(width: 1200, height: 700)
}
