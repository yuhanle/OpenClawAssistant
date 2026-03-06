//
//  ConfigView.swift
//  配置设置视图
//

import SwiftUI

struct ConfigView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var configContent = ""
    @State private var isEditing = false
    @State private var showingRestartAlert = false
    @State private var saveError: String?
    
    private let configPath = "\(NSHomeDirectory())/.openclaw/openclaw.json"
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题栏
            HStack {
                Text("配置设置")
                    .font(.headline)
                Spacer()
                
                if isEditing {
                    Button("取消") {
                        isEditing = false
                        loadConfig()
                    }
                    Button("保存") {
                        saveConfig()
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("编辑") {
                        isEditing = true
                    }
                }
            }
            .padding()
            
            // 配置文件路径显示
            HStack {
                Text(configPath)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            
            Divider()
            
            // 配置编辑器
            if isEditing {
                TextEditor(text: $configContent)
                    .font(.system(.body, design: .monospaced))
                    .scrollContentBackground(.hidden)
            } else {
                ScrollView {
                    if configContent.hasPrefix("// 无法读取") {
                        ContentUnavailableView {
                            Label("无法加载配置", systemImage: "exclamationmark.triangle")
                        } description: {
                            Text(configContent)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } actions: {
                            Button("创建默认配置") {
                                createDefaultConfig()
                            }
                        }
                    } else {
                        Text(configContent)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                }
            }
        }
        .task {
            loadConfig()
        }
        .alert("配置已保存", isPresented: $showingRestartAlert) {
            Button("稍后重启", role: .cancel) {}
            Button("立即重启") {
                Task {
                    _ = try? await viewModel.runCommand("openclaw restart")
                }
            }
        } message: {
            Text("配置已更新。需要重启 OpenClaw 才能生效。")
        }
        .alert("保存失败", isPresented: .constant(saveError != nil)) {
            Button("确定") {
                saveError = nil
            }
        } message: {
            if let error = saveError {
                Text(error)
            }
        }
    }
    
    private func loadConfig() {
        configContent = viewModel.loadConfig()
    }
    
    private func saveConfig() {
        do {
            try viewModel.saveConfig(configContent)
            isEditing = false
            showingRestartAlert = true
            saveError = nil
        } catch {
            saveError = "保存失败: \(error.localizedDescription)"
        }
    }
    
    private func createDefaultConfig() {
        let defaultConfig = """
        {
          "agents": {
            "main": {
              "model": "kimi/kimi-k2.5"
            }
          },
          "channels": {
            "feishu": {
              "enabled": true
            }
          }
        }
        """
        configContent = defaultConfig
        isEditing = true
    }
}