import Foundation
import IOKit
import IOKit.ps

// MARK: - 电池监控器
@MainActor
public class BatteryMonitor: ObservableObject {
    public static let shared = BatteryMonitor()

    @Published public var batteryInfo: BatteryInfo = BatteryInfo()
    @Published public var isMonitoring = false

    private var timer: Timer?
    private let refreshInterval: TimeInterval = 5.0

    private init() {}

    public func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        updateBatteryInfo()
        timer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateBatteryInfo()
            }
        }
    }

    public func stopMonitoring() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }

    public func refresh() {
        updateBatteryInfo()
    }

    private func updateBatteryInfo() {
        batteryInfo = collectBatteryInfo()
    }

    private func collectBatteryInfo() -> BatteryInfo {
        // 从 IORegistry 读取完整电池信息
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else {
            return collectFromPowerSources()
        }
        defer { IOObjectRelease(service) }

        func intVal(_ key: String) -> Int {
            (IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Int) ?? 0
        }
        func boolVal(_ key: String) -> Bool {
            (IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Bool) ?? false
        }
        func doubleVal(_ key: String) -> Double {
            (IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Double) ?? 0.0
        }

        // 读取关键信息
        let currentCapacityMah = intVal("AppleRawCurrentCapacity")  // 实际 mAh
        let designCapacity  = intVal("DesignCapacity")  // 设计容量 mAh
        let cycleCount      = intVal("CycleCount")
        let isCharging      = boolVal("IsCharging")
        let isFullyCharged  = boolVal("FullyCharged")
        let externalConnected = boolVal("ExternalConnected")

        // 用于内部计算但不展示
        let voltage         = Double(intVal("Voltage")) / 1000.0
        let amperage        = intVal("Amperage")
        let temperature     = Double(intVal("Temperature")) / 100.0
        let timeToEmpty     = intVal("TimeRemaining")
        let timeToFull      = intVal("AvgTimeToFull")

        let powerSource: PowerSource = externalConnected ? .ac : .battery
        let timeRemaining = isCharging ? timeToFull : timeToEmpty

        // 健康度 = 当前实际容量 / 出厂设计容量 × 100
        let healthPercentage = designCapacity > 0 ? Double(currentCapacityMah) / Double(designCapacity) * 100 : 0
        let health = BatteryHealth.from(percentage: min(healthPercentage, 100))

        return BatteryInfo(
            isPresent: true,
            isCharging: isCharging,
            isFullyCharged: isFullyCharged,
            currentCapacity: currentCapacityMah,
            maxCapacity: currentCapacityMah,
            designCapacity: designCapacity,
            cycleCount: cycleCount,
            temperature: temperature,
            voltage: voltage,
            amperage: amperage,
            timeRemaining: timeRemaining,
            powerSource: powerSource,
            health: health,
            healthPercentage: healthPercentage
        )
    }

    // 降级方案：从 IOPowerSources 读取
    private func collectFromPowerSources() -> BatteryInfo {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef],
              let source = sources.first,
              let desc = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any] else {
            return BatteryInfo(isPresent: false)
        }

        let isCharging     = desc[kIOPSIsChargingKey] as? Bool ?? false
        let currentCap     = desc[kIOPSCurrentCapacityKey] as? Int ?? 0
        let maxCap         = desc[kIOPSMaxCapacityKey] as? Int ?? 0
        let timeRemaining  = desc[kIOPSTimeToEmptyKey] as? Int ?? -1
        let powerState     = desc[kIOPSPowerSourceStateKey] as? String ?? ""
        let powerSource: PowerSource = powerState == kIOPSACPowerValue ? .ac : .battery

        return BatteryInfo(
            isPresent: true,
            isCharging: isCharging,
            currentCapacity: currentCap,
            maxCapacity: maxCap,
            timeRemaining: timeRemaining,
            powerSource: powerSource
        )
    }
}
