import Foundation
import SQLite3

// MARK: - 数据持久化管理器
public class DataPersistence {
    public static let shared = DataPersistence()

    private var db: OpaquePointer?
    private let dbPath: String

    private init() {
        // 数据库路径：~/Library/Application Support/zClarity/data.db
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        let appDir = appSupport.appendingPathComponent("zClarity")

        // 创建目录
        try? FileManager.default.createDirectory(
            at: appDir,
            withIntermediateDirectories: true
        )

        dbPath = appDir.appendingPathComponent("data.db").path
        openDatabase()
        createTables()
    }

    deinit {
        closeDatabase()
    }

    // 打开数据库
    private func openDatabase() {
        if sqlite3_open(dbPath, &db) != SQLITE_OK {
            print("数据库打开失败")
        }
    }

    // 关闭数据库
    private func closeDatabase() {
        if db != nil {
            sqlite3_close(db)
            db = nil
        }
    }

    // 创建表
    private func createTables() {
        // CPU 历史表
        let cpuTable = """
        CREATE TABLE IF NOT EXISTS cpu_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            usage REAL NOT NULL
        );
        """

        // 内存历史表
        let memoryTable = """
        CREATE TABLE IF NOT EXISTS memory_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            usage REAL NOT NULL
        );
        """

        // 网络历史表
        let networkTable = """
        CREATE TABLE IF NOT EXISTS network_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            upload_speed INTEGER NOT NULL,
            download_speed INTEGER NOT NULL
        );
        """

        // 传感器历史表
        let sensorTable = """
        CREATE TABLE IF NOT EXISTS sensor_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            cpu_temperature REAL,
            fan_speed INTEGER
        );
        """

        // 电池历史表
        let batteryTable = """
        CREATE TABLE IF NOT EXISTS battery_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp INTEGER NOT NULL,
            percentage REAL NOT NULL,
            is_charging INTEGER NOT NULL,
            cycle_count INTEGER NOT NULL
        );
        """

        executeSQL(cpuTable)
        executeSQL(memoryTable)
        executeSQL(networkTable)
        executeSQL(sensorTable)
        executeSQL(batteryTable)

        // 创建索引以提高查询性能
        executeSQL("CREATE INDEX IF NOT EXISTS idx_cpu_timestamp ON cpu_history(timestamp);")
        executeSQL("CREATE INDEX IF NOT EXISTS idx_memory_timestamp ON memory_history(timestamp);")
        executeSQL("CREATE INDEX IF NOT EXISTS idx_network_timestamp ON network_history(timestamp);")
        executeSQL("CREATE INDEX IF NOT EXISTS idx_sensor_timestamp ON sensor_history(timestamp);")
        executeSQL("CREATE INDEX IF NOT EXISTS idx_battery_timestamp ON battery_history(timestamp);")
    }

    // 执行 SQL
    private func executeSQL(_ sql: String) {
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) != SQLITE_DONE {
                print("SQL 执行失败: \(sql)")
            }
        }
        sqlite3_finalize(statement)
    }

    // 批量保存数据（使用事务）
    public func saveSystemSnapshot(
        timestamp: Date,
        cpuUsage: Double,
        memoryUsage: Double,
        uploadSpeed: UInt64,
        downloadSpeed: UInt64,
        cpuTemp: Double?,
        fanSpeed: Int?,
        batteryPercentage: Double?,
        isCharging: Bool?,
        cycleCount: Int?
    ) {
        executeSQL("BEGIN TRANSACTION;")

        saveCPUData(timestamp: timestamp, usage: cpuUsage)
        saveMemoryData(timestamp: timestamp, usage: memoryUsage)
        saveNetworkData(timestamp: timestamp, uploadSpeed: uploadSpeed, downloadSpeed: downloadSpeed)
        saveSensorData(timestamp: timestamp, cpuTemp: cpuTemp, fanSpeed: fanSpeed)

        if let percentage = batteryPercentage, let charging = isCharging, let cycle = cycleCount {
            saveBatteryData(timestamp: timestamp, percentage: percentage, isCharging: charging, cycleCount: cycle)
        }

        executeSQL("COMMIT;")
    }

    private func saveCPUData(timestamp: Date, usage: Double) {
        let sql = "INSERT INTO cpu_history (timestamp, usage) VALUES (?, ?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(timestamp.timeIntervalSince1970))
            sqlite3_bind_double(statement, 2, usage)
            sqlite3_step(statement)
        }
        sqlite3_finalize(statement)
    }

    private func saveMemoryData(timestamp: Date, usage: Double) {
        let sql = "INSERT INTO memory_history (timestamp, usage) VALUES (?, ?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(timestamp.timeIntervalSince1970))
            sqlite3_bind_double(statement, 2, usage)
            sqlite3_step(statement)
        }
        sqlite3_finalize(statement)
    }

    private func saveNetworkData(timestamp: Date, uploadSpeed: UInt64, downloadSpeed: UInt64) {
        let sql = "INSERT INTO network_history (timestamp, upload_speed, download_speed) VALUES (?, ?, ?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(timestamp.timeIntervalSince1970))
            sqlite3_bind_int64(statement, 2, Int64(uploadSpeed))
            sqlite3_bind_int64(statement, 3, Int64(downloadSpeed))
            sqlite3_step(statement)
        }
        sqlite3_finalize(statement)
    }

    private func saveSensorData(timestamp: Date, cpuTemp: Double?, fanSpeed: Int?) {
        let sql = "INSERT INTO sensor_history (timestamp, cpu_temperature, fan_speed) VALUES (?, ?, ?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(timestamp.timeIntervalSince1970))
            if let temp = cpuTemp {
                sqlite3_bind_double(statement, 2, temp)
            } else {
                sqlite3_bind_null(statement, 2)
            }
            if let speed = fanSpeed {
                sqlite3_bind_int(statement, 3, Int32(speed))
            } else {
                sqlite3_bind_null(statement, 3)
            }
            sqlite3_step(statement)
        }
        sqlite3_finalize(statement)
    }

    private func saveBatteryData(timestamp: Date, percentage: Double, isCharging: Bool, cycleCount: Int) {
        let sql = "INSERT INTO battery_history (timestamp, percentage, is_charging, cycle_count) VALUES (?, ?, ?, ?);"
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(timestamp.timeIntervalSince1970))
            sqlite3_bind_double(statement, 2, percentage)
            sqlite3_bind_int(statement, 3, isCharging ? 1 : 0)
            sqlite3_bind_int(statement, 4, Int32(cycleCount))
            sqlite3_step(statement)
        }
        sqlite3_finalize(statement)
    }

    // 清理旧数据（保留最近7天）
    public func cleanOldData() {
        let sevenDaysAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let timestamp = Int64(sevenDaysAgo.timeIntervalSince1970)

        let tables = ["cpu_history", "memory_history", "network_history", "sensor_history", "battery_history"]
        for table in tables {
            executeSQL("DELETE FROM \(table) WHERE timestamp < \(timestamp);")
        }

        executeSQL("VACUUM;")
    }

    // 查询历史数据
    public func queryCPUHistory(from: Date, to: Date) -> [DataPoint] {
        return queryHistory(table: "cpu_history", column: "usage", from: from, to: to)
    }

    public func queryMemoryHistory(from: Date, to: Date) -> [DataPoint] {
        return queryHistory(table: "memory_history", column: "usage", from: from, to: to)
    }

    public func queryNetworkDownloadHistory(from: Date, to: Date) -> [DataPoint] {
        return queryHistory(table: "network_history", column: "download_speed", from: from, to: to)
    }

    public func queryNetworkUploadHistory(from: Date, to: Date) -> [DataPoint] {
        return queryHistory(table: "network_history", column: "upload_speed", from: from, to: to)
    }

    private func queryHistory(table: String, column: String, from: Date, to: Date) -> [DataPoint] {
        let sql = "SELECT timestamp, \(column) FROM \(table) WHERE timestamp BETWEEN ? AND ? ORDER BY timestamp;"
        var statement: OpaquePointer?
        var results: [DataPoint] = []

        if sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_int64(statement, 1, Int64(from.timeIntervalSince1970))
            sqlite3_bind_int64(statement, 2, Int64(to.timeIntervalSince1970))

            while sqlite3_step(statement) == SQLITE_ROW {
                let timestamp = sqlite3_column_int64(statement, 0)
                let value = sqlite3_column_double(statement, 1)
                results.append(DataPoint(
                    timestamp: Date(timeIntervalSince1970: TimeInterval(timestamp)),
                    value: value
                ))
            }
        }
        sqlite3_finalize(statement)
        return results
    }

    // 获取数据库大小
    public func getDatabaseSize() -> UInt64 {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: dbPath),
              let size = attributes[.size] as? UInt64 else {
            return 0
        }
        return size
    }
}
