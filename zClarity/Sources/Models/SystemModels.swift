//
//  SystemModels.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

// MARK: - CPU 信息
public struct CPUInfo: Codable {
    public let coreCount: Int
    public let totalUsage: Double
    public let perCoreUsage: [Double]
    public let userUsage: Double
    public let systemUsage: Double
    public let idleUsage: Double
    public let frequency: Double?
    public let temperature: Double?

    public static let empty = CPUInfo(
        coreCount: 0,
        totalUsage: 0,
        perCoreUsage: [],
        userUsage: 0,
        systemUsage: 0,
        idleUsage: 100,
        frequency: nil,
        temperature: nil
    )
}

// MARK: - 内存信息
public struct MemoryInfo: Codable {
    public let total: UInt64
    public let used: UInt64
    public let free: UInt64
    public let active: UInt64
    public let inactive: UInt64
    public let wired: UInt64
    public let compressed: UInt64
    public let swapUsed: UInt64
    public let swapTotal: UInt64
    public let pressure: MemoryPressure

    public var usagePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100
    }

    public static let empty = MemoryInfo(
        total: 0,
        used: 0,
        free: 0,
        active: 0,
        inactive: 0,
        wired: 0,
        compressed: 0,
        swapUsed: 0,
        swapTotal: 0,
        pressure: .normal
    )
}

public enum MemoryPressure: String, Codable {
    case normal = "正常"
    case warning = "警告"
    case critical = "危险"
}

// MARK: - 磁盘信息
public struct DiskInfo: Codable, Identifiable {
    public let id: String
    public let name: String
    public let mountPoint: String
    public let fileSystem: String
    public let total: UInt64
    public let used: UInt64
    public let free: UInt64

    public var usagePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100
    }

    public var freePercentage: Double {
        guard total > 0 else { return 0 }
        return Double(free) / Double(total) * 100
    }
}

// MARK: - 网络信息
public struct NetworkInfo: Codable {
    public let uploadSpeed: UInt64    // bytes per second
    public let downloadSpeed: UInt64  // bytes per second
    public let totalUploaded: UInt64
    public let totalDownloaded: UInt64
    public let interfaces: [NetworkInterface]

    public static let empty = NetworkInfo(
        uploadSpeed: 0,
        downloadSpeed: 0,
        totalUploaded: 0,
        totalDownloaded: 0,
        interfaces: []
    )
}

public struct NetworkInterface: Codable, Identifiable {
    public let id: String
    public let name: String
    public let ipAddress: String?
    public let macAddress: String?
    public let isActive: Bool
}

// MARK: - 系统快照
public struct SystemSnapshot: Codable {
    public let timestamp: Date
    public let cpu: CPUInfo
    public let memory: MemoryInfo
    public let disks: [DiskInfo]
    public let network: NetworkInfo
    public let sensor: SensorInfo
    public let temperatureSensors: [TemperatureSensor]
    public let fans: [FanInfo]

    public init(
        timestamp: Date,
        cpu: CPUInfo,
        memory: MemoryInfo,
        disks: [DiskInfo],
        network: NetworkInfo,
        sensor: SensorInfo,
        temperatureSensors: [TemperatureSensor],
        fans: [FanInfo]
    ) {
        self.timestamp = timestamp
        self.cpu = cpu
        self.memory = memory
        self.disks = disks
        self.network = network
        self.sensor = sensor
        self.temperatureSensors = temperatureSensors
        self.fans = fans
    }
}

// MARK: - 数据点（用于图表）
public struct DataPoint: Identifiable, Equatable {
    public let id = UUID()
    public let timestamp: Date
    public let value: Double

    public init(timestamp: Date, value: Double) {
        self.timestamp = timestamp
        self.value = value
    }

    public var x: Double {
        timestamp.timeIntervalSince1970
    }

    public var y: Double {
        value
    }

    public static func == (lhs: DataPoint, rhs: DataPoint) -> Bool {
        lhs.id == rhs.id
    }
}
