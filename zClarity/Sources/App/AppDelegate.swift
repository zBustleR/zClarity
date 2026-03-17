//
//  AppDelegate.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 在主线程初始化数据采集
        Task { @MainActor in
            SystemMonitor.shared.initialize()
        }

        // 延迟加载次要模块
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.loadSecondaryModules()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        SystemMonitor.shared.stopMonitoring()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false // 关闭窗口不退出应用，保持菜单栏图标
    }

    private func loadSecondaryModules() {
        Task { @MainActor in
            // 请求通知权限
            await NotificationManager.shared.requestAuthorization()
            NotificationManager.shared.loadConfig()

            // 清理旧数据（每次启动时）
            DataPersistence.shared.cleanOldData()
        }
    }
}
