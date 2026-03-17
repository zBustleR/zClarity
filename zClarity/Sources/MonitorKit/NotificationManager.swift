import Foundation
import UserNotifications

// MARK: - 通知类型
public enum NotificationType: String, Codable, Sendable {
    case cpuHigh = "CPU使用率过高"
    case memoryHigh = "内存使用率过高"
    case diskLow = "磁盘空间不足"
    case batteryLow = "电池电量低"
    case temperatureHigh = "温度过高"
    case processKilled = "进程已终止"
}

// MARK: - 通知配置
public struct NotificationConfig: Codable {
    public var enabled: Bool
    public var cpuThreshold: Double          // CPU 阈值 (%)
    public var memoryThreshold: Double       // 内存阈值 (%)
    public var diskThreshold: Double         // 磁盘阈值 (%)
    public var batteryThreshold: Double      // 电池阈值 (%)
    public var temperatureThreshold: Double  // 温度阈值 (°C)

    public init(
        enabled: Bool = true,
        cpuThreshold: Double = 80.0,
        memoryThreshold: Double = 85.0,
        diskThreshold: Double = 10.0,
        batteryThreshold: Double = 20.0,
        temperatureThreshold: Double = 80.0
    ) {
        self.enabled = enabled
        self.cpuThreshold = cpuThreshold
        self.memoryThreshold = memoryThreshold
        self.diskThreshold = diskThreshold
        self.batteryThreshold = batteryThreshold
        self.temperatureThreshold = temperatureThreshold
    }
}

// MARK: - 通知管理器
@MainActor
public class NotificationManager: ObservableObject {
    public static let shared = NotificationManager()

    @Published public var config: NotificationConfig
    @Published public var isAuthorized = false

    private let center: UNUserNotificationCenter?
    private var lastNotificationTime: [NotificationType: Date] = [:]
    private let cooldownInterval: TimeInterval = 300  // 5分钟冷却时间

    private init() {
        // 安全地获取通知中心
        self.center = UNUserNotificationCenter.current()

        self.config = NotificationConfig()

        if center != nil {
            Task {
                await checkAuthorization()
            }
        }
    }

    // 请求通知权限
    public func requestAuthorization() async {
        guard let center = center else {
            print("⚠️ 通知中心不可用")
            return
        }

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isAuthorized = granted
        } catch {
            print("通知权限请求失败: \(error)")
            isAuthorized = false
        }
    }

    // 检查通知权限
    private func checkAuthorization() async {
        guard let center = center else { return }
        let settings = await center.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // 发送通知
    public func sendNotification(type: NotificationType, message: String) {
        guard config.enabled, isAuthorized, let center = center else { return }

        // 检查冷却时间
        if let lastTime = lastNotificationTime[type],
           Date().timeIntervalSince(lastTime) < cooldownInterval {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = type.rawValue
        content.body = message
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        center.add(request) { [weak self] error in
            if error == nil {
                Task { @MainActor in
                    self?.lastNotificationTime[type] = Date()
                }
            }
        }
    }

    // 检查系统状态并发送通知
    public func checkSystemStatus(
        cpuUsage: Double,
        memoryUsage: Double,
        diskUsage: Double,
        batteryPercentage: Double,
        temperature: Double
    ) {
        // CPU 检查
        if cpuUsage > config.cpuThreshold {
            sendNotification(
                type: .cpuHigh,
                message: "CPU使用率达到 \(Int(cpuUsage))%，建议关闭不必要的应用"
            )
        }

        // 内存检查
        if memoryUsage > config.memoryThreshold {
            sendNotification(
                type: .memoryHigh,
                message: "内存使用率达到 \(Int(memoryUsage))%，建议释放内存"
            )
        }

        // 磁盘检查
        if diskUsage < config.diskThreshold {
            sendNotification(
                type: .diskLow,
                message: "磁盘剩余空间仅 \(Int(diskUsage))%，建议清理文件"
            )
        }

        // 电池检查
        if batteryPercentage < config.batteryThreshold {
            sendNotification(
                type: .batteryLow,
                message: "电池电量仅剩 \(Int(batteryPercentage))%，请及时充电"
            )
        }

        // 温度检查
        if temperature > config.temperatureThreshold {
            sendNotification(
                type: .temperatureHigh,
                message: "系统温度达到 \(Int(temperature))°C，建议降低负载"
            )
        }
    }

    // 保存配置
    public func saveConfig() {
        if let encoded = try? JSONEncoder().encode(config) {
            UserDefaults.standard.set(encoded, forKey: "NotificationConfig")
        }
    }

    // 加载配置
    public func loadConfig() {
        if let data = UserDefaults.standard.data(forKey: "NotificationConfig"),
           let decoded = try? JSONDecoder().decode(NotificationConfig.self, from: data) {
            config = decoded
        }
    }
}