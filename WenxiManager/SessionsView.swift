//
//  SessionsView.swift
//  会话历史视图 - 读取会话记录和消息
//

import SwiftUI

struct SessionsView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var selectedSession: SessionInfo?
    @State private var sessionMessages: [SessionMessage] = []
    @State private var isLoadingMessages = false
    
    var body: some View {
        NavigationSplitView {
            VStack {
                if viewModel.isLoading && viewModel.sessions.isEmpty {
                    ProgressView()
                        .frame(maxHeight: .infinity)
                } else if viewModel.sessions.isEmpty {
                    ContentUnavailableView {
                        Label("暂无会话", systemImage: "bubble.left.and.bubble.right")
                    } description: {
                        Text("暂无会话记录")
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List(viewModel.sessions, selection: $selectedSession) { session in
                        SessionRow(session: session)
                            .tag(session)
                    }
                }
            }
            .navigationTitle("会话历史 (\(viewModel.sessions.count))")
            .toolbar {
                ToolbarItem {
                    Button(action: {
                        Task {
                            await viewModel.fetchSessions()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        } detail: {
            VStack(spacing: 0) {
                if let session = selectedSession {
                    // 会话头部信息
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.id)
                                .font(.headline)
                            Text("类型: \(session.type) • 状态: \(session.status)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        
                        if isLoadingMessages {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                    }
                    .padding()
                    
                    Divider()
                    
                    // 会话消息历史
                    if sessionMessages.isEmpty && !isLoadingMessages {
                        ContentUnavailableView {
                            Label("暂无消息", systemImage: "message")
                        } description: {
                            Text("该会话暂无历史消息记录")
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(sessionMessages) { msg in
                                    MessageBubble(message: msg)
                                }
                            }
                            .padding()
                        }
                    }
                } else {
                    ContentUnavailableView {
                        Label("选择会话", systemImage: "bubble.left.and.bubble.right")
                    } description: {
                        Text("从左侧选择一个会话查看历史消息")
                    }
                    .frame(maxHeight: .infinity)
                }
            }
        }
        .task {
            await viewModel.fetchSessions()
        }
        .onChange(of: selectedSession) { _, newSession in
            if let session = newSession {
                Task {
                    await loadSessionMessages(session)
                }
            }
        }
    }
    
    private func loadSessionMessages(_ session: SessionInfo) async {
        isLoadingMessages = true
        defer { isLoadingMessages = false }
        
        // 尝试从会话存储中读取历史消息
        do {
            let output = try await viewModel.runCommand("openclaw sessions history \(session.id) 2>&1 || echo 'No history'")
            sessionMessages = parseSessionHistory(output)
        } catch {
            sessionMessages = []
        }
    }
    
    private func parseSessionHistory(_ output: String) -> [SessionMessage] {
        var messages: [SessionMessage] = []
        let lines = output.split(separator: "\n")
        
        // 解析历史消息输出
        // 格式可能是: [时间] 角色: 内容
        for line in lines {
            let lineStr = String(line).trimmingCharacters(in: .whitespaces)
            
            // 跳过空行和错误信息
            if lineStr.isEmpty || lineStr.contains("error") || lineStr.contains("No history") {
                continue
            }
            
            // 尝试解析时间戳和消息
            let isUser = lineStr.contains("user") || lineStr.contains("User") || lineStr.contains(">")
            let role = isUser ? "用户" : "AI"
            
            messages.append(SessionMessage(
                id: UUID(),
                role: role,
                content: lineStr,
                timestamp: Date()
            ))
        }
        
        return messages
    }
}

struct SessionRow: View {
    let session: SessionInfo
    
    var statusColor: Color {
        switch session.status.lowercased() {
        case "active", "running", "just now": return .green
        case "paused", "idle": return .yellow
        case "error", "failed": return .red
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.id)
                    .font(.system(.body, design: .monospaced))
                    .lineLimit(1)
                Spacer()
                StatusBadge(status: session.status, color: statusColor)
            }
            
            HStack {
                Label(session.type, systemImage: "cpu")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !session.lastActivity.isEmpty {
                    Spacer()
                    Text(session.lastActivity)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct StatusBadge: View {
    let status: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(status)
                .font(.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .background(color.opacity(0.2))
        .cornerRadius(4)
    }
}

struct SessionMessage: Identifiable {
    let id: UUID
    let role: String
    let content: String
    let timestamp: Date
}

struct MessageBubble: View {
    let message: SessionMessage
    
    var isUser: Bool {
        message.role == "用户" || message.role == "user"
    }
    
    var body: some View {
        HStack {
            if isUser {
                Spacer()
            }
            
            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.role)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(message.content)
                    .padding(12)
                    .background(isUser ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                    .cornerRadius(12)
                
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            if !isUser {
                Spacer()
            }
        }
    }
}