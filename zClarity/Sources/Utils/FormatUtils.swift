//
//  FormatUtils.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation

/// 格式化工具函数
enum FormatUtils {

    // MARK: - 内存格式化

    static func formatMemory(_ bytes: UInt64) -> String {
        let kb: Double = 1024
        let mb = kb * 1024
        let gb = mb * 1024
        let tb = gb * 1024

        let value = Double(bytes)

        if value < kb {
            return "\(Int(value)) B"
        } else if value < mb {
            return String(format: "%.1f KB", value / kb)
        } else if value < gb {
            return String(format: "%.1f MB", value / mb)
        } else if value < tb {
            return String(format: "%.1f GB", value / gb)
        } else {
            return String(format: "%.1f TB", value / tb)
        }
    }

    // MARK: - 网络速度格式化

    static func formatSpeed(_ bytesPerSecond: UInt64) -> String {
        return formatMemory(bytesPerSecond) + "/s"
    }

    // MARK: - 频率格式化

    static func formatFrequency(_ hz: Double) -> String {
        if hz < 1000 {
            return String(format: "%.0f MHz", hz)
        } else {
            return String(format: "%.2f GHz", hz / 1000)
        }
    }

    // MARK: - 百分比格式化

    static func formatPercentage(_ value: Double, decimals: Int = 1) -> String {
        return String(format: "%.\(decimals)f%%", value)
    }

    // MARK: - 时间格式化

    static func formatUptime(_ seconds: TimeInterval) -> String {
        let days = Int(seconds) / 86400
        let hours = (Int(seconds) % 86400) / 3600
        let minutes = (Int(seconds) % 3600) / 60

        if days > 0 {
            return "\(days)天\(hours)小时"
        } else if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else {
            return "\(minutes)分钟"
        }
    }

    // MARK: - 温度格式化

    static func formatTemperature(_ celsius: Double) -> String {
        return String(format: "%.1f°C", celsius)
    }
}
