//
//  MonitorKit.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Foundation
import Darwin

/// MonitorKit - 系统信息采集框架
public class MonitorKit {
    public static let shared = MonitorKit()

    private var lastCPUTicks: (user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)?

    private init() {}

    // MARK: - CPU 信息采集

    public func fetchCPUInfo() -> CPUInfo {
        var cpuInfo = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &cpuInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else {
            return CPUInfo.empty
        }

        let currentTicks = (
            user: cpuInfo.cpu_ticks.0,
            system: cpuInfo.cpu_ticks.1,
            idle: cpuInfo.cpu_ticks.2,
            nice: cpuInfo.cpu_ticks.3
        )

        var totalUsage = 0.0
        var userUsage = 0.0
        var systemUsage = 0.0
        var idleUsage = 0.0

        if let last = lastCPUTicks {
            let userDiff = Double(currentTicks.user - last.user)
            let systemDiff = Double(currentTicks.system - last.system)
            let idleDiff = Double(currentTicks.idle - last.idle)
            let niceDiff = Double(currentTicks.nice - last.nice)

            let totalDiff = userDiff + systemDiff + idleDiff + niceDiff
            if totalDiff > 0 {
                userUsage = (userDiff / totalDiff) * 100
                systemUsage = (systemDiff / totalDiff) * 100
                idleUsage = (idleDiff / totalDiff) * 100
                totalUsage = 100 - idleUsage
            }
        }

        lastCPUTicks = currentTicks

        let coreCount = ProcessInfo.processInfo.processorCount

        return CPUInfo(
            coreCount: coreCount,
            totalUsage: totalUsage,
            perCoreUsage: [],
            userUsage: userUsage,
            systemUsage: systemUsage,
            idleUsage: idleUsage,
            frequency: getCPUFrequency(),
            temperature: nil
        )
    }

    private func getCPUFrequency() -> Double? {
        var freq: Int64 = 0
        var size = MemoryLayout<Int64>.size

        let result = sysctlbyname("hw.cpufrequency", &freq, &size, nil, 0)
        guard result == 0 else { return nil }

        return Double(freq) / 1_000_000_000 // 转换为 GHz
    }

    // MARK: - 内存信息采集

    public func fetchMemoryInfo() -> MemoryInfo {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else {
            return MemoryInfo.empty
        }

        let pageSize = UInt64(vm_kernel_page_size)

        let free = UInt64(stats.free_count) * pageSize
        let active = UInt64(stats.active_count) * pageSize
        let inactive = UInt64(stats.inactive_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize

        // 获取总内存
        var totalMemory: UInt64 = 0
        var size = MemoryLayout<UInt64>.size
        sysctlbyname("hw.memsize", &totalMemory, &size, nil, 0)

        let used = active + wired + compressed
        let swapUsed = getSwapUsage()

        // 计算内存压力
        let usagePercentage = Double(used) / Double(totalMemory) * 100
        let pressure: MemoryPressure
        if usagePercentage < 60 {
            pressure = .normal
        } else if usagePercentage < 80 {
            pressure = .warning
        } else {
            pressure = .critical
        }

        return MemoryInfo(
            total: totalMemory,
            used: used,
            free: free,
            active: active,
            inactive: inactive,
            wired: wired,
            compressed: compressed,
            swapUsed: swapUsed,
            swapTotal: 0, // 需要额外实现
            pressure: pressure
        )
    }

    private func getSwapUsage() -> UInt64 {
        var swapUsage: xsw_usage = xsw_usage()
        var size = MemoryLayout<xsw_usage>.size

        let result = sysctlbyname("vm.swapusage", &swapUsage, &size, nil, 0)
        guard result == 0 else { return 0 }

        return swapUsage.xsu_used
    }

    // MARK: - 磁盘信息采集

    public func fetchDiskInfo() -> [DiskInfo] {
        let fileManager = FileManager.default
        guard let mountedVolumes = fileManager.mountedVolumeURLs(
            includingResourceValuesForKeys: [.volumeNameKey],
            options: [.skipHiddenVolumes]
        ) else {
            return []
        }

        return mountedVolumes.compactMap { url in
            var stat = statfs()
            let path = url.path

            guard statfs(path, &stat) == 0 else { return nil }

            let total = UInt64(stat.f_blocks) * UInt64(stat.f_bsize)
            let free = UInt64(stat.f_bfree) * UInt64(stat.f_bsize)
            let used = total - free

            // 安全地从 C 字符串转换
            let name = withUnsafeBytes(of: stat.f_mntfromname) { buffer in
                String(cString: buffer.bindMemory(to: CChar.self).baseAddress!)
            }
            let fileSystem = withUnsafeBytes(of: stat.f_fstypename) { buffer in
                String(cString: buffer.bindMemory(to: CChar.self).baseAddress!)
            }

            return DiskInfo(
                id: path,
                name: name,
                mountPoint: path,
                fileSystem: fileSystem,
                total: total,
                used: used,
                free: free
            )
        }
    }

    // MARK: - 网络信息采集

    private var lastNetworkStats: (bytesIn: UInt64, bytesOut: UInt64, timestamp: Date)?
    private let networkLock = NSLock()

    public func fetchNetworkInfo() -> NetworkInfo {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else {
            return NetworkInfo.empty
        }
        defer { freeifaddrs(ifaddr) }

        var totalBytesIn: UInt64 = 0
        var totalBytesOut: UInt64 = 0
        var interfaces: [NetworkInterface] = []

        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }

            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)

            // 跳过回环接口
            if name == "lo0" { continue }

            // 获取接口数据
            if let data = interface.ifa_data {
                let networkData = data.assumingMemoryBound(to: if_data.self).pointee
                totalBytesIn += UInt64(networkData.ifi_ibytes)
                totalBytesOut += UInt64(networkData.ifi_obytes)
            }

            // 获取 IP 地址
            var ipAddress: String?
            if let addr = interface.ifa_addr, addr.pointee.sa_family == UInt8(AF_INET) {
                var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(addr, socklen_t(addr.pointee.sa_len),
                              &hostname, socklen_t(hostname.count),
                              nil, 0, NI_NUMERICHOST) == 0 {
                    ipAddress = String(cString: hostname)
                }
            }

            // 只添加活跃的网络接口
            if ipAddress != nil {
                interfaces.append(NetworkInterface(
                    id: name,
                    name: name,
                    ipAddress: ipAddress,
                    macAddress: nil,
                    isActive: true
                ))
            }
        }

        // 计算速度
        var uploadSpeed: UInt64 = 0
        var downloadSpeed: UInt64 = 0

        networkLock.lock()
        defer { networkLock.unlock() }

        if let last = lastNetworkStats {
            let timeDiff = Date().timeIntervalSince(last.timestamp)
            if timeDiff > 0 {
                let bytesInDiff = totalBytesIn > last.bytesIn ? totalBytesIn - last.bytesIn : 0
                let bytesOutDiff = totalBytesOut > last.bytesOut ? totalBytesOut - last.bytesOut : 0

                downloadSpeed = UInt64(Double(bytesInDiff) / timeDiff)
                uploadSpeed = UInt64(Double(bytesOutDiff) / timeDiff)
            }
        }

        lastNetworkStats = (totalBytesIn, totalBytesOut, Date())

        return NetworkInfo(
            uploadSpeed: uploadSpeed,
            downloadSpeed: downloadSpeed,
            totalUploaded: totalBytesOut,
            totalDownloaded: totalBytesIn,
            interfaces: interfaces
        )
    }

    // MARK: - 传感器信息采集

    public func fetchSensorInfo() -> SensorInfo {
        let smc = SMCKit.shared

        let cpuTemp = smc.readCPUTemperature()
        let gpuTemp = smc.readGPUTemperature()

        let fanCount = smc.getFanCount()
        let fanSpeed = fanCount > 0 ? smc.readFanSpeed(fan: 0) : nil

        let cpuInfo = fetchCPUInfo()
        let powerUsage = 10.0 + (cpuInfo.totalUsage / 100.0) * 40.0

        return SensorInfo(
            cpuTemperature: cpuTemp,
            gpuTemperature: gpuTemp,
            fanSpeed: fanSpeed,
            fanCount: fanCount,
            powerUsage: powerUsage
        )
    }

    public func fetchTemperatureSensors() -> [TemperatureSensor] {
        let sensorInfo = fetchSensorInfo()
        var sensors: [TemperatureSensor] = []

        if let cpuTemp = sensorInfo.cpuTemperature {
            sensors.append(TemperatureSensor(
                id: "cpu",
                name: "CPU",
                temperature: cpuTemp,
                maxTemperature: 100.0
            ))
        }

        if let gpuTemp = sensorInfo.gpuTemperature {
            sensors.append(TemperatureSensor(
                id: "gpu",
                name: "GPU",
                temperature: gpuTemp,
                maxTemperature: 100.0
            ))
        }

        return sensors
    }

    public func fetchFans() -> [FanInfo] {
        let smc = SMCKit.shared
        let allFans = smc.getAllFans()

        return allFans.enumerated().map { index, fan in
            FanInfo(
                id: "fan\(index)",
                name: allFans.count > 1 ? "风扇 \(index + 1)" : "系统风扇",
                currentSpeed: fan.speed,
                minSpeed: fan.min,
                maxSpeed: fan.max
            )
        }
    }

    // MARK: - 进程信息采集

    public func fetchProcesses() -> [AppProcessInfo] {
        var processes: [AppProcessInfo] = []
        var count: Int = 0

        // 获取所有进程 PID
        let result = proc_listallpids(nil, 0)
        guard result > 0 else { return [] }

        count = Int(result)
        var pids = [Int32](repeating: 0, count: count)

        let pidCount = proc_listallpids(&pids, Int32(count * MemoryLayout<Int32>.size))
        guard pidCount > 0 else { return [] }

        // 获取每个进程的信息（限制数量以提高性能）
        for pid in pids.prefix(min(Int(pidCount), 200)) {
            guard pid > 0 else { continue }

            var pathBuffer = [CChar](repeating: 0, count: 4096)
            let pathLength = proc_pidpath(pid, &pathBuffer, 4096)

            guard pathLength > 0 else { continue }

            let fullPath = String(cString: pathBuffer)
            let name = (fullPath as NSString).lastPathComponent

            // 获取进程信息
            var taskInfo = proc_taskinfo()
            let size = MemoryLayout<proc_taskinfo>.size
            let result = proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &taskInfo, Int32(size))

            guard result == size else { continue }

            let cpuUsage = Double(taskInfo.pti_total_user + taskInfo.pti_total_system) / 1_000_000.0
            let memoryUsage = UInt64(taskInfo.pti_resident_size)
            let threads = Int(taskInfo.pti_threadnum)

            processes.append(AppProcessInfo(
                id: pid,
                name: name,
                cpuUsage: cpuUsage,
                memoryUsage: memoryUsage,
                threads: threads,
                state: .running,
                user: "user"
            ))
        }

        return processes
    }
}
