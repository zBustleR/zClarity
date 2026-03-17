import Foundation

// MARK: - 电池信息模型
public struct BatteryInfo: Codable {
    public let isPresent: Bool
    public let isCharging: Bool
    public let isFullyCharged: Bool
    public let currentCapacity: Int
    public let maxCapacity: Int
    public let designCapacity: Int
    public let cycleCount: Int
    public let temperature: Double
    public let voltage: Double
    public let amperage: Int
    public let timeRemaining: Int
    public let powerSource: PowerSource
    public let health: BatteryHealth
    public let healthPercentage: Double

    public init(
        isPresent: Bool = false,
        isCharging: Bool = false,
        isFullyCharged: Bool = false,
        currentCapacity: Int = 0,
        maxCapacity: Int = 0,
        designCapacity: Int = 0,
        cycleCount: Int = 0,
        temperature: Double = 0,
        voltage: Double = 0,
        amperage: Int = 0,
        timeRemaining: Int = -1,
        powerSource: PowerSource = .battery,
        health: BatteryHealth = .unknown,
        healthPercentage: Double = 0
    ) {
        self.isPresent = isPresent
        self.isCharging = isCharging
        self.isFullyCharged = isFullyCharged
        self.currentCapacity = currentCapacity
        self.maxCapacity = maxCapacity
        self.designCapacity = designCapacity
        self.cycleCount = cycleCount
        self.temperature = temperature
        self.voltage = voltage
        self.amperage = amperage
        self.timeRemaining = timeRemaining
        self.powerSource = powerSource
        self.health = health
        self.healthPercentage = healthPercentage
    }

    public var percentage: Double {
        guard maxCapacity > 0 else { return 0 }
        return Double(currentCapacity) / Double(maxCapacity) * 100
    }
}

// MARK: - 电源类型
public enum PowerSource: String, Codable {
    case battery = "Battery"        // 电池供电
    case ac = "AC Power"            // 交流电源
    case ups = "UPS"                // 不间断电源
    case unknown = "Unknown"        // 未知
}

// MARK: - 电池健康状态
public enum BatteryHealth: String, Codable {
    case good = "Good"              // 良好
    case fair = "Fair"              // 一般
    case poor = "Poor"              // 较差
    case replace = "Replace Soon"   // 需要更换
    case unknown = "Unknown"        // 未知

    // 根据健康度百分比判断
    public static func from(percentage: Double) -> BatteryHealth {
        switch percentage {
        case 80...100:
            return .good
        case 60..<80:
            return .fair
        case 40..<60:
            return .poor
        case 0..<40:
            return .replace
        default:
            return .unknown
        }
    }
}
