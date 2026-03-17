//
//  zClarityApp.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

@main
struct zClarityApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var systemMonitor = SystemMonitor.shared
    @StateObject private var themeManager = ThemeManager.shared

    var body: some Scene {
        WindowGroup(id: "main") {
            ContentView()
                .environmentObject(systemMonitor)
                .environmentObject(themeManager)
                .frame(minWidth: 800, minHeight: 600)
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                    themeManager.updateSystemAppearance()
                }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
                    themeManager.updateSystemAppearance()
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("关于 zClarity") {
                    NSApplication.shared.orderFrontStandardAboutPanel()
                }
            }
        }

        MenuBarExtra {
            MenuBarPopoverView()
                .environmentObject(systemMonitor)
                .environmentObject(themeManager)
        } label: {
            MenuBarIconView()
                .environmentObject(systemMonitor)
        }
        .menuBarExtraStyle(.window)

        Settings {
            PreferencesView()
                .environmentObject(systemMonitor)
                .environmentObject(themeManager)
        }
    }
}
