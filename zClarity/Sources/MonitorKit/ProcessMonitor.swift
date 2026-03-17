//
//  ProcessMonitor.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation
import Combine

/// 进程监控管理器
@MainActor
class ProcessMonitor: ObservableObject {
    static let shared = ProcessMonitor()

    @Published var processes: [AppProcessInfo] = []
    @Published var isMonitoring = false
    @Published var sortOption: ProcessSortOption = .cpu
    @Published var searchText: String = ""

    private var timer: Timer?
    private let refreshInterval: TimeInterval = 2.0

    private init() {}

    var filteredProcesses: [AppProcessInfo] {
        let filtered = searchText.isEmpty
            ? processes
            : processes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }

        return sortOption.sort(filtered)
    }

    func startMonitoring() {
        guard !isMonitoring else { return }

        isMonitoring = true
        updateProcesses()

        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateProcesses()
            }
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
        isMonitoring = false
    }

    func updateProcesses() {
        Task.detached(priority: .userInitiated) {
            let processes = MonitorKit.shared.fetchProcesses()

            await MainActor.run {
                self.processes = processes
            }
        }
    }

    func killProcess(_ pid: Int32) -> Bool {
        let result = kill(pid, SIGTERM)
        if result == 0 {
            updateProcesses()
            return true
        }
        return false
    }
}
