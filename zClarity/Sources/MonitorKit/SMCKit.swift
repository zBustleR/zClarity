import Foundation
import IOKit
import AppKit

// MARK: - SMC 数据结构

private struct SMCKeyData {
    var key: UInt32 = 0
    var vers: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = (0, 0, 0, 0, 0, 0)
    var pLimitData: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    var keyInfo: SMCKeyInfoData = SMCKeyInfoData()
    var result: UInt8 = 0
    var status: UInt8 = 0
    var data8: UInt8 = 0
    var data32: UInt32 = 0
    var bytes: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
}

private struct SMCKeyInfoData {
    var dataSize: UInt32 = 0
    var dataType: UInt32 = 0
    var dataAttributes: UInt8 = 0
}

// MARK: - SMC 传感器读取
public class SMCKit {
    public static let shared = SMCKit()

    private var connection: io_connect_t = 0
    private var isAvailable = false
    private var hasShownPermissionAlert = false

    private let KERNEL_INDEX_SMC: Int32 = 2
    private let SMC_CMD_READ_KEYINFO: UInt8 = 9
    private let SMC_CMD_READ_BYTES: UInt8 = 5

    private init() {
        isAvailable = openSMC()
        if !isAvailable && !hasShownPermissionAlert {
            showPermissionAlert()
            hasShownPermissionAlert = true
        }
    }

    deinit {
        closeSMC()
    }

    private func openSMC() -> Bool {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard service != 0 else { return false }

        let result = IOServiceOpen(service, mach_task_self_, 0, &connection)
        IOObjectRelease(service)

        return result == kIOReturnSuccess
    }

    private func closeSMC() {
        if connection != 0 {
            IOServiceClose(connection)
            connection = 0
        }
    }

    // 读取 CPU 温度
    public func readCPUTemperature() -> Double? {
        guard isAvailable else { return nil }
        return readKey("TC0P") ?? readKey("TC0D") ?? readKey("TC0E") ?? readKey("TC0F")
    }

    // 读取 GPU 温度
    public func readGPUTemperature() -> Double? {
        guard isAvailable else { return nil }
        return readKey("TG0P") ?? readKey("TG0D")
    }

    // 读取风扇转速
    public func readFanSpeed(fan: Int = 0) -> Int? {
        guard isAvailable else { return nil }
        let key = String(format: "F%dAc", fan)
        return readKey(key).map { Int($0) }
    }

    // 读取风扇数量
    public func getFanCount() -> Int {
        guard isAvailable else { return 0 }
        return readKey("FNum").map { Int($0) } ?? 0
    }

    // 读取所有风扇信息
    public func getAllFans() -> [(speed: Int, min: Int, max: Int)] {
        let count = getFanCount()
        guard count > 0 else { return [] }

        return (0..<count).compactMap { i in
            guard let speed = readFanSpeed(fan: i),
                  let min = readKey(String(format: "F%dMn", i)).map({ Int($0) }),
                  let max = readKey(String(format: "F%dMx", i)).map({ Int($0) }) else {
                return nil
            }
            return (speed, min, max)
        }
    }

    private func readKey(_ key: String) -> Double? {
        guard isAvailable, key.count == 4 else { return nil }

        var inputData = SMCKeyData()
        var outputData = SMCKeyData()

        inputData.key = fourCharToUInt32(key)
        inputData.data8 = SMC_CMD_READ_KEYINFO

        let inputSize = MemoryLayout<SMCKeyData>.size
        var outputSize = MemoryLayout<SMCKeyData>.size

        let result = IOConnectCallStructMethod(
            connection,
            UInt32(KERNEL_INDEX_SMC),
            &inputData,
            inputSize,
            &outputData,
            &outputSize
        )

        guard result == kIOReturnSuccess else { return nil }

        inputData.keyInfo = outputData.keyInfo
        inputData.data8 = SMC_CMD_READ_BYTES

        let readResult = IOConnectCallStructMethod(
            connection,
            UInt32(KERNEL_INDEX_SMC),
            &inputData,
            inputSize,
            &outputData,
            &outputSize
        )

        guard readResult == kIOReturnSuccess else { return nil }

        return parseValue(outputData)
    }

    private func fourCharToUInt32(_ str: String) -> UInt32 {
        var result: UInt32 = 0
        for char in str.utf8 {
            result = (result << 8) | UInt32(char)
        }
        return result
    }

    private func parseValue(_ data: SMCKeyData) -> Double? {
        let dataType = data.keyInfo.dataType
        let bytes = withUnsafeBytes(of: data.bytes) { Array($0) }

        // sp78 = signed fixed point (temperature)
        if dataType == fourCharToUInt32("sp78") {
            let value = (Int16(bytes[0]) << 8) | Int16(bytes[1])
            return Double(value) / 256.0
        }

        // fpe2 = floating point
        if dataType == fourCharToUInt32("fpe2") {
            let value = (UInt16(bytes[0]) << 8) | UInt16(bytes[1])
            return Double(value) / 4.0
        }

        // ui16 = unsigned 16-bit integer
        if dataType == fourCharToUInt32("ui16") || dataType == fourCharToUInt32("{fpe") {
            return Double((UInt16(bytes[0]) << 8) | UInt16(bytes[1]))
        }

        // ui8 = unsigned 8-bit integer
        if dataType == fourCharToUInt32("ui8\0") {
            return Double(bytes[0])
        }

        return nil
    }

    private func showPermissionAlert() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "需要系统传感器访问权限"
            alert.informativeText = "zClarity 需要访问系统管理控制器(SMC)来读取温度和风扇信息。\n\n如果传感器数据无法显示，请确保：\n1. 应用未在沙盒模式下运行\n2. 您的 Mac 支持 SMC 传感器访问\n3. 尝试重新启动应用"
            alert.alertStyle = .informational
            alert.addButton(withTitle: "了解")
            alert.runModal()
        }
    }
}
