//
//  WenxiManagerApp.swift
//  呱呱AI - 你的AI助手管理器
//

import SwiftUI
import AppKit
import AppKit

@main
struct WenxiManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var viewModel = AppViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 600)
                .environmentObject(viewModel)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandMenu("呱呱AI") {
                Button("发送消息...") {
                    NotificationCenter.default.post(name: .showQuickMessage, object: nil)
                }
                .keyboardShortcut("n", modifiers: .command)
                
                Divider()
                
                Button("刷新状态") {
                    NotificationCenter.default.post(name: .refreshStatus, object: nil)
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarItem: NSStatusItem?
    var viewModel: AppViewModel?
    var statusUpdateTimer: Timer?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 设置状态栏
        setupStatusBar()
        
        // 初始化 ViewModel
        viewModel = AppViewModel()
        
        // 启动定时器更新状态
        startStatusUpdateTimer()
        
        // 初始刷新状态
        Task {
            await viewModel?.refreshStatus()
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        statusUpdateTimer?.invalidate()
    }
    
    // 设置状态栏
    func setupStatusBar() {
        let statusBar = NSStatusBar.system
        statusBarItem = statusBar.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusBarItem?.button {
            button.image = NSImage(systemSymbolName: "globe", accessibilityDescription: "呱呱AI")
            button.image?.size = NSSize(width: 18, height: 18)
        }
        
        setupStatusBarMenu()
    }
    
    // 设置状态栏菜单
    func setupStatusBarMenu() {
        let menu = NSMenu()
        
        // 标题
        let titleItem = NSMenuItem(title: "呱呱AI", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        
        // 网关状态
        let statusItem = NSMenuItem(title: "网关: 检查中...", action: nil, keyEquivalent: "")
        statusItem.tag = 100
        statusItem.isEnabled = false
        menu.addItem(statusItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 显示主窗口
        let showItem = NSMenuItem(title: "显示主窗口", action: #selector(showMainWindow), keyEquivalent: "")
        showItem.target = self
        menu.addItem(showItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 网关控制
        let startItem = NSMenuItem(title: "启动网关", action: #selector(startGateway), keyEquivalent: "")
        startItem.target = self
        startItem.tag = 1
        menu.addItem(startItem)
        
        let stopItem = NSMenuItem(title: "停止网关", action: #selector(stopGateway), keyEquivalent: "")
        stopItem.target = self
        stopItem.tag = 2
        menu.addItem(stopItem)
        
        let restartItem = NSMenuItem(title: "重启网关", action: #selector(restartGateway), keyEquivalent: "")
        restartItem.target = self
        restartItem.tag = 3
        menu.addItem(restartItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // 退出
        let quitItem = NSMenuItem(title: "退出呱呱AI", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusBarItem?.menu = menu
    }
    
    // 更新状态栏菜单
    @MainActor
    func updateStatusBarMenu() {
        guard let menu = statusBarItem?.menu else { return }
        
        // 更新网关状态
        if let statusItem = menu.item(withTag: 100) {
            let running = viewModel?.gatewayRunning ?? false
            statusItem.title = running ? "✅ 网关: 运行中" : "❌ 网关: 已停止"
        }
        
        // 更新按钮状态
        let running = viewModel?.gatewayRunning ?? false
        let isLoading = viewModel?.isLoading ?? false
        
        if let startItem = menu.item(withTag: 1) {
            startItem.isEnabled = !running && !isLoading
        }
        if let stopItem = menu.item(withTag: 2) {
            stopItem.isEnabled = running && !isLoading
        }
        if let restartItem = menu.item(withTag: 3) {
            restartItem.isEnabled = !isLoading
        }
        
        // 更新图标
        if let button = statusBarItem?.button {
            let symbolName = running ? "globe" : "globe.desk"
            button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "呱呱AI")
            button.image?.size = NSSize(width: 18, height: 18)
        }
    }
    
    // 启动定时器
    func startStatusUpdateTimer() {
        statusUpdateTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            Task {
                await self.viewModel?.refreshStatus()
                await MainActor.run {
                    self.updateStatusBarMenu()
                }
            }
        }
    }
    
    // 显示主窗口
    @objc func showMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        
        // 显示所有窗口
        for window in NSApp.windows {
            if window.title.contains("呱呱AI") || window.title == "呱呱AI" {
                window.makeKeyAndOrderFront(nil)
            }
        }
    }
    
    // 启动网关
    @objc func startGateway() {
        Task {
            await viewModel?.startGateway()
            await MainActor.run {
                self.updateStatusBarMenu()
            }
        }
    }
    
    // 停止网关
    @objc func stopGateway() {
        Task {
            await viewModel?.stopGateway()
            await MainActor.run {
                self.updateStatusBarMenu()
            }
        }
    }
    
    // 重启网关
    @objc func restartGateway() {
        Task {
            await viewModel?.restartGateway()
            await MainActor.run {
                self.updateStatusBarMenu()
            }
        }
    }
    
    // 退出应用
    @objc func quitApp() {
        NSApp.terminate(nil)
    }
    
    // 窗口关闭时不退出应用
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}

extension Notification.Name {
    static let showQuickMessage = Notification.Name("showQuickMessage")
    static let refreshStatus = Notification.Name("refreshStatus")
}