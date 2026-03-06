//
//  DashboardView.swift
//  仪表盘视图 - 带 Loading 效果
//

import SwiftUI

struct DashboardView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var isFirstLoad = true
    
    var body: some View {
        ZStack {
            // 主内容
            ScrollView {
                VStack(spacing: 20) {
                    // 标题
                    HStack {
                        Text("系统状态")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Spacer()
                        Button(action: {
                            Task {
                                await viewModel.refreshStatus()
                            }
                        }) {
                            Image(systemName: "arrow.clockwise")
                        }
                        .disabled(viewModel.isLoading)
                    }
                    .padding(.horizontal)
                    
                    // 状态卡片网格
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        StatusCard(
                            title: "OpenClaw",
                            value: viewModel.openclawStatus?.version ?? "--",
                            icon: "laptopcomputer",
                            color: .orange,
                            isActive: viewModel.openclawStatus?.isHealthy ?? false
                        )
                        
                        StatusCard(
                            title: "网关状态",
                            value: viewModel.gatewayRunning ? "运行中" : "已停止",
                            icon: "network",
                            color: viewModel.gatewayRunning ? .green : .red,
                            isActive: viewModel.gatewayRunning
                        )
                        
                        StatusCard(
                            title: "当前模型",
                            value: viewModel.openclawStatus?.model ?? "--",
                            icon: "cpu",
                            color: .blue,
                            isActive: viewModel.openclawStatus != nil
                        )
                        
                        StatusCard(
                            title: "会话 ID",
                            value: viewModel.openclawStatus?.sessionId.prefix(8).description ?? "--",
                            icon: "person.fill",
                            color: .purple,
                            isActive: viewModel.openclawStatus != nil
                        )
                    }
                    .padding(.horizontal)
                    
                    // 错误信息显示
                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                            Spacer()
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }
                    
                    // 网关控制
                    GatewayControlView(viewModel: viewModel)
                        .padding()
                    
                    // 快速操作
                    QuickActionsView(viewModel: viewModel)
                        .padding()
                    
                    if let lastRefresh = viewModel.lastRefreshTime {
                        Text("上次更新: \(lastRefresh.formatted())")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top)
                    }
                }
                .padding(.vertical)
            }
            
            // Loading 遮罩 - 首次加载时显示
            if viewModel.isLoading && viewModel.openclawStatus == nil {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    
                    Text("正在获取系统状态...")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("请稍候")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.6))
                .ignoresSafeArea()
            }
        }
        .task {
            isFirstLoad = true
            await viewModel.refreshStatus()
            isFirstLoad = false
        }
    }
}

// MARK: - 状态卡片

struct StatusCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let isActive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Spacer()
                Circle()
                    .fill(isActive ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .lineLimit(1)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(radius: 1)
    }
}

// MARK: - 网关控制

struct GatewayControlView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var isRestarting = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("网关控制")
                .font(.headline)
            
            HStack(spacing: 16) {
                Button(action: {
                    Task {
                        await viewModel.startGateway()
                        // 启动后刷新状态
                        await viewModel.refreshStatus()
                    }
                }) {
                    Label("启动网关", systemImage: "play.fill")
                }
                .disabled(viewModel.gatewayRunning || viewModel.isLoading)
                .buttonStyle(.borderedProminent)
                .tint(.green)
                
                Button(action: {
                    Task {
                        await viewModel.stopGateway()
                        // 停止后立即刷新状态
                        await viewModel.refreshStatus()
                    }
                }) {
                    Label("停止网关", systemImage: "stop.fill")
                }
                .disabled(!viewModel.gatewayRunning || viewModel.isLoading)
                .buttonStyle(.borderedProminent)
                .tint(.red)
                
                // 重启按钮 + Loading 指示器
                HStack(spacing: 6) {
                    if isRestarting {
                        ProgressView()
                            .controlSize(.small)
                            .scaleEffect(0.6)
                    }
                    
                    Button(action: {
                        Task {
                            isRestarting = true
                            await viewModel.restartGateway()
                            isRestarting = false
                            // 重启完成后刷新状态
                            await viewModel.refreshStatus()
                        }
                    }) {
                        Label("重启网关", systemImage: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading || isRestarting)
                    .buttonStyle(.bordered)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

// MARK: - 快速操作

struct QuickActionsView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showingMessageSheet = false
    @State private var showingLogsSheet = false
    @State private var showingRestartAlert = false
    @State private var logsContent = ""
    @State private var isLoadingLogs = false
    @State private var restartStatus = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速操作")
                .font(.headline)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    title: "发送消息",
                    icon: "message.fill",
                    color: .blue
                ) {
                    showingMessageSheet = true
                }
                
                QuickActionButton(
                    title: "查看日志",
                    icon: "doc.text.fill",
                    color: .orange
                ) {
                    Task {
                        isLoadingLogs = true
                        showingLogsSheet = true
                        logsContent = await viewModel.getLogs()
                        isLoadingLogs = false
                    }
                }
                
                QuickActionButton(
                    title: "重启服务",
                    icon: "arrow.clockwise.circle.fill",
                    color: .purple
                ) {
                    Task {
                        restartStatus = await viewModel.restartService()
                        showingRestartAlert = true
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .sheet(isPresented: $showingMessageSheet) {
            QuickMessageSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showingLogsSheet) {
            LogsSheet(logsContent: logsContent, isLoading: isLoadingLogs)
        }
        .alert("重启服务", isPresented: $showingRestartAlert) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(restartStatus)
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
            }
            .frame(width: 80, height: 70)
        }
        .buttonStyle(.bordered)
    }
}

// MARK: - 快速消息弹窗

struct QuickMessageSheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    @State private var message = ""
    @State private var selectedChannel = "feishu"
    @State private var isSending = false
    @State private var sendResult: String?
    
    var body: some View {
        VStack(spacing: 16) {
            Text("发送消息给呱呱AI")
                .font(.headline)
            
            TextEditor(text: $message)
                .frame(height: 100)
                .border(Color.gray.opacity(0.3))
            
            Picker("频道", selection: $selectedChannel) {
                Text("飞书").tag("feishu")
                Text("Telegram").tag("telegram")
                Text("Discord").tag("discord")
            }
            .pickerStyle(.segmented)
            
            if let result = sendResult {
                Text(result)
                    .font(.caption)
                    .foregroundColor(result.contains("失败") ? .red : .green)
            }
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                if isSending {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Button("发送") {
                        Task {
                            isSending = true
                            do {
                                try await viewModel.sendMessage(message, channel: selectedChannel)
                                sendResult = "发送成功！"
                                try? await Task.sleep(nanoseconds: 1_000_000_000)
                                dismiss()
                            } catch {
                                sendResult = "发送失败: \(error.localizedDescription)"
                            }
                            isSending = false
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(message.isEmpty)
                }
            }
        }
        .padding()
        .frame(width: 400)
    }
}

// MARK: - 日志查看弹窗

struct LogsSheet: View {
    @Environment(\.dismiss) var dismiss
    let logsContent: String
    let isLoading: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("OpenClaw 日志")
                    .font(.headline)
                Spacer()
                Button("关闭") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
            .padding()
            
            Divider()
            
            if isLoading {
                ProgressView("正在加载日志...")
                    .frame(maxHeight: .infinity)
            } else if logsContent.isEmpty {
                ContentUnavailableView {
                    Label("无日志内容", systemImage: "doc.text")
                } description: {
                    Text("无法读取日志文件")
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    Text(logsContent)
                        .font(.system(.body, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .textSelection(.enabled)
                }
            }
        }
        .frame(width: 700, height: 500)
    }
}