//
//  QuickChatView.swift
//  快速对话视图 - 与AI模型对话
//

import SwiftUI

struct QuickChatView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var messageText = ""
    @State private var chatHistory: [ChatMessage] = []
    @State private var isSending = false
    @State private var sendResult: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题栏
            HStack {
                Text("与呱呱AI对话")
                    .font(.headline)
                Spacer()
                Text("直接连接 AI 模型")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            
            Divider()
            
            // 聊天历史
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(chatHistory) { message in
                        ChatBubble(message: message)
                    }
                    
                    if let result = sendResult {
                        Text(result)
                            .font(.caption)
                            .foregroundColor(result.contains("失败") || result.contains("错误") ? .red : .green)
                            .padding(.horizontal)
                    }
                }
                .padding()
            }
            
            Divider()
            
            // 输入框
            HStack(spacing: 12) {
                TextField("输入消息...", text: $messageText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...5)
                    .onSubmit {
                        sendMessage()
                    }
                    .disabled(isSending)
                
                Button(action: sendMessage) {
                    if isSending {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                    }
                }
                .disabled(messageText.isEmpty || isSending)
            }
            .padding()
        }
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let message = messageText
        
        chatHistory.append(ChatMessage(content: message, isUser: true, timestamp: Date()))
        messageText = ""
        isSending = true
        sendResult = nil
        
        Task {
            do {
                // 发送消息到模型并获取回复
                let response = try await viewModel.sendToModel(message)
                await MainActor.run {
                    chatHistory.append(ChatMessage(
                        content: response,
                        isUser: false,
                        timestamp: Date()
                    ))
                    sendResult = "✅ 已收到回复"
                    isSending = false
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        sendResult = nil
                    }
                }
            } catch {
                await MainActor.run {
                    chatHistory.append(ChatMessage(
                        content: "获取回复失败: \(error.localizedDescription)",
                        isUser: false,
                        timestamp: Date(),
                        isError: true
                    ))
                    sendResult = "❌ 发送失败"
                    isSending = false
                }
            }
        }
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
    var isError: Bool = false
}

struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(12)
                    .background(
                        message.isError ? Color.red.opacity(0.2) :
                        message.isUser ? Color.blue.opacity(0.2) : Color.green.opacity(0.2)
                    )
                    .foregroundColor(message.isError ? .red : .primary)
                    .cornerRadius(16)
                
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            if !message.isUser {
                Spacer()
            }
        }
    }
}