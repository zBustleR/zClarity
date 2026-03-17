//
//  SystemMonitor.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation
import Combine

/// 系统监控管理器 - 单例模式
@MainActor
class SystemMonitor: ObservableObject {
    static let shared = SystemMonitor()

    // MARK: - Published Properties

    @Published var cpuData: CPUInfo = .empty
    @Published var memoryData: MemoryInfo = .empty
    @Published var diskData: [DiskInfo] = []
    @Published var networkData: NetworkInfo = .empty
    @Published var sensorData: SensorInfo = .empty
    @Published var temperatureSensors: [TemperatureSensor] = []
    @Published var fans: [FanInfo] = []

    // MARK: - History Data

    private let historyDuration: TimeInterval = 3600 // 1小时
    private var cpuHistory: RingBuffer<DataPoint>
    private var memoryHistory: RingBuffer<DataPoint>
    private var networkUploadHistory: RingBuffer<DataPoint>
    private var networkDownloadHistory: RingBuffer<DataPoint>
    private var cpuTemperatureHistory: RingBuffer<DataPoint>
    private var fanSpeedHistory: RingBuffer<DataPoint>

    // MARK: - Private Properties

    private var timer: DispatchSourceTimer?
    private let collectionQueue = DispatchQueue(
        label: "com.zclarity.datacollection",
        qos: .userInitiated
    )
    private let notificationManager = NotificationManager.shared
    private let dataPersistence = DataPersistence.shared

    private var isMonitoring = false
    private var refreshRate: TimeInterval = 2.0
    private var saveCounter = 0

    private init() {
        let capacity = Int(historyDuration / refreshRate)
        cpuHistory = RingBuffer<DataPoint>(capacity: capacity)
        memoryHistory = RingBuffer<DataPoint>(capacity: capacity)
        networkUploadHistory = RingBuffer<DataPoint>(capacity: capacity)
        networkDownloadHistory = RingBuffer<DataPoint>(capacity: capacity)
        cpuTemperatureHistory = RingBuffer<DataPoint>(capacity: capacity)
        fanSpeedHistory = RingBuffer<DataPoint>(capacity: capacity)
    }

    // MARK: - Public Methods

    func initialize() {
        print("SystemMonitor: Initializing...")
        startMonitoring(refreshRate: refreshRate)
    }

    func startMonitoring(refreshRate: TimeInterval = 1.0) {
        guard !isMonitoring else { return }

        self.refreshRate = refreshRate
        isMonitoring = true

        print("SystemMonitor: Starting monitoring with refresh rate: \(refreshRate)s")

        timer = DispatchSource.makeTimerSource(queue: collectionQueue)
        timer?.schedule(deadline: .now(), repeating: refreshRate)
        timer?.setEventHandler { [weak self] in
            self?.collectData()
        }
        timer?.resume()

        // 立即采集一次数据
        collectData()
    }

    func stopMonitoring() {
        guard isMonitoring else { return }

        print("SystemMonitor: Stopping monitoring")

        timer?.cancel()
        timer = nil
        isMonitoring = false
    }

    func getCPUHistory(last n: Int = 60) -> [DataPoint] {
        return cpuHistory.getLast(n)
    }

    func getMemoryHistory(last n: Int = 60) -> [DataPoint] {
        return memoryHistory.getLast(n)
    }

    func getNetworkUploadHistory(last n: Int = 60) -> [DataPoint] {
        return networkUploadHistory.getLast(n)
    }

    func getNetworkDownloadHistory(last n: Int = 60) -> [DataPoint] {
        return networkDownloadHistory.getLast(n)
    }

    func getCPUTemperatureHistory(last n: Int = 60) -> [DataPoint] {
        return cpuTemperatureHistory.getLast(n)
    }

    func getFanSpeedHistory(last n: Int = 60) -> [DataPoint] {
        return fanSpeedHistory.getLast(n)
    }

    // MARK: - Private Methods

    private func collectData() {
        let snapshot = createSnapshot()

        Task { @MainActor in
            self.cpuData = snapshot.cpu
            self.memoryData = snapshot.memory
            self.diskData = snapshot.disks
            self.networkData = snapshot.network
            self.sensorData = snapshot.sensor
            self.temperatureSensors = snapshot.temperatureSensors
            self.fans = snapshot.fans

            // 更新历史数据
            let timestamp = Date()
            self.cpuHistory.append(DataPoint(
                timestamp: timestamp,
                value: snapshot.cpu.totalUsage
            ))
            self.memoryHistory.append(DataPoint(
                timestamp: timestamp,
                value: snapshot.memory.usagePercentage
            ))
            self.networkUploadHistory.append(DataPoint(
                timestamp: timestamp,
                value: Double(snapshot.network.uploadSpeed)
            ))
            self.networkDownloadHistory.append(DataPoint(
                timestamp: timestamp,
                value: Double(snapshot.network.downloadSpeed)
            ))

            if let cpuTemp = snapshot.sensor.cpuTemperature {
                self.cpuTemperatureHistory.append(DataPoint(
                    timestamp: timestamp,
                    value: cpuTemp
                ))
            }

            if let fanSpeed = snapshot.sensor.fanSpeed {
                self.fanSpeedHistory.append(DataPoint(
                    timestamp: timestamp,
                    value: Double(fanSpeed)
                ))
            }

            // 检查系统状态并发送通知
            self.checkAndNotify(snapshot: snapshot)

            // 每30秒保存一次数据到数据库（避免频繁写入）
            self.saveCounter += 1
            if self.saveCounter >= 30 {
                self.saveCounter = 0
                self.saveToDatabase(snapshot: snapshot, timestamp: timestamp)
            }
        }
    }

    private func saveToDatabase(snapshot: SystemSnapshot, timestamp: Date) {
        let battery = BatteryMonitor.shared.batteryInfo

        dataPersistence.saveSystemSnapshot(
            timestamp: timestamp,
            cpuUsage: snapshot.cpu.totalUsage,
            memoryUsage: snapshot.memory.usagePercentage,
            uploadSpeed: snapshot.network.uploadSpeed,
            downloadSpeed: snapshot.network.downloadSpeed,
            cpuTemp: snapshot.sensor.cpuTemperature,
            fanSpeed: snapshot.sensor.fanSpeed,
            batteryPercentage: battery.isPresent ? battery.percentage : nil,
            isCharging: battery.isPresent ? battery.isCharging : nil,
            cycleCount: battery.isPresent ? battery.cycleCount : nil
        )
    }

    private func checkAndNotify(snapshot: SystemSnapshot) {
        // 获取电池信息（如果有）
        let batteryPercentage = BatteryMonitor.shared.batteryInfo.percentage

        notificationManager.checkSystemStatus(
            cpuUsage: snapshot.cpu.totalUsage,
            memoryUsage: snapshot.memory.usagePercentage,
            diskUsage: snapshot.disks.first?.freePercentage ?? 100,
            batteryPercentage: batteryPercentage,
            temperature: snapshot.sensor.cpuTemperature ?? 0
        )
    }

    private func createSnapshot() -> SystemSnapshot {
        let cpu = MonitorKit.shared.fetchCPUInfo()
        let memory = MonitorKit.shared.fetchMemoryInfo()
        let disks = MonitorKit.shared.fetchDiskInfo()
        let network = MonitorKit.shared.fetchNetworkInfo()
        let sensor = MonitorKit.shared.fetchSensorInfo()
        let temperatureSensors = MonitorKit.shared.fetchTemperatureSensors()
        let fans = MonitorKit.shared.fetchFans()

        return SystemSnapshot(
            timestamp: Date(),
            cpu: cpu,
            memory: memory,
            disks: disks,
            network: network,
            sensor: sensor,
            temperatureSensors: temperatureSensors,
            fans: fans
        )
    }
}
