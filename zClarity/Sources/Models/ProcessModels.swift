//
//  ProcessModels.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

// MARK: - 进程信息

public struct AppProcessInfo: Identifiable, Codable {
    public let id: Int32 // PID
    public let name: String
    public let cpuUsage: Double
    public let memoryUsage: UInt64
    public let threads: Int
    public let state: ProcessState
    public let user: String

    public init(
        id: Int32,
        name: String,
        cpuUsage: Double,
        memoryUsage: UInt64,
        threads: Int,
        state: ProcessState,
        user: String
    ) {
        self.id = id
        self.name = name
        self.cpuUsage = cpuUsage
        self.memoryUsage = memoryUsage
        self.threads = threads
        self.state = state
        self.user = user
    }

    public var memoryMB: Double {
        Double(memoryUsage) / 1024 / 1024
    }
}

public enum ProcessState: String, Codable {
    case running = "运行中"
    case sleeping = "休眠"
    case stopped = "已停止"
    case zombie = "僵尸"
    case unknown = "未知"
}

// MARK: - 进程排序

public enum ProcessSortOption: String, CaseIterable {
    case cpu = "CPU"
    case memory = "内存"
    case name = "名称"
    case pid = "PID"

    public func sort(_ processes: [AppProcessInfo]) -> [AppProcessInfo] {
        switch self {
        case .cpu:
            return processes.sorted { $0.cpuUsage > $1.cpuUsage }
        case .memory:
            return processes.sorted { $0.memoryUsage > $1.memoryUsage }
        case .name:
            return processes.sorted { $0.name.lowercased() < $1.name.lowercased() }
        case .pid:
            return processes.sorted { $0.id < $1.id }
        }
    }
}
