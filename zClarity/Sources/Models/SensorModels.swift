//
//  SensorModels.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

// MARK: - 传感器信息

public struct SensorInfo: Codable {
    public let cpuTemperature: Double?
    public let gpuTemperature: Double?
    public let fanSpeed: Int?
    public let fanCount: Int
    public let powerUsage: Double?

    public init(
        cpuTemperature: Double?,
        gpuTemperature: Double?,
        fanSpeed: Int?,
        fanCount: Int,
        powerUsage: Double?
    ) {
        self.cpuTemperature = cpuTemperature
        self.gpuTemperature = gpuTemperature
        self.fanSpeed = fanSpeed
        self.fanCount = fanCount
        self.powerUsage = powerUsage
    }

    public static let empty = SensorInfo(
        cpuTemperature: nil,
        gpuTemperature: nil,
        fanSpeed: nil,
        fanCount: 0,
        powerUsage: nil
    )
}

// MARK: - 温度传感器

public struct TemperatureSensor: Identifiable, Codable {
    public let id: String
    public let name: String
    public let temperature: Double
    public let maxTemperature: Double

    public init(id: String, name: String, temperature: Double, maxTemperature: Double = 100.0) {
        self.id = id
        self.name = name
        self.temperature = temperature
        self.maxTemperature = maxTemperature
    }

    public var percentage: Double {
        (temperature / maxTemperature) * 100
    }

    public var status: TemperatureStatus {
        if temperature < 50 { return .normal }
        if temperature < 70 { return .warm }
        if temperature < 85 { return .hot }
        return .critical
    }
}

public enum TemperatureStatus: String, Codable {
    case normal = "正常"
    case warm = "温暖"
    case hot = "过热"
    case critical = "危险"
}

// MARK: - 风扇信息

public struct FanInfo: Identifiable, Codable {
    public let id: String
    public let name: String
    public let currentSpeed: Int
    public let minSpeed: Int
    public let maxSpeed: Int

    public init(id: String, name: String, currentSpeed: Int, minSpeed: Int = 1200, maxSpeed: Int = 6000) {
        self.id = id
        self.name = name
        self.currentSpeed = currentSpeed
        self.minSpeed = minSpeed
        self.maxSpeed = maxSpeed
    }

    public var percentage: Double {
        let range = Double(maxSpeed - minSpeed)
        guard range > 0 else { return 0 }
        return Double(currentSpeed - minSpeed) / range * 100
    }
}
