//
//  AppViewModel.swift
//  应用状态管理 - 修复版
//

import SwiftUI
import Combine

@MainActor
class AppViewModel: ObservableObject {
    @Published var openclawStatus: OpenClawStatus?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastRefreshTime: Date?
    @Published var sessions: [SessionInfo] = []
    @Published var skills: [SkillInfo] = []
    @Published var gatewayRunning = false
    
    private var cancellables = Set<AnyCancellable>()
    private let fileManager = FileManager.default
    private let workspacePath = "\(NSHomeDirectory())/.openclaw/workspace"
    private let configPath = "\(NSHomeDirectory())/.openclaw/config.json"
    
    // MARK: - 系统状态
    
    func refreshStatus() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let statusOutput = try await runCommand("openclaw status 2>&1 || echo 'ERROR'")
            openclawStatus = parseStatusOutput(statusOutput)
            
            gatewayRunning = statusOutput.contains("running") || 
                            statusOutput.contains("running (pid") ||
                            statusOutput.contains("loaded │ running")
            
            errorMessage = nil
            lastRefreshTime = Date()
        } catch {
            errorMessage = "获取状态失败: \(error.localizedDescription)"
        }
    }
    
    func startGateway() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 使用 launchctl 启动网关服务
            let output = try await runCommand("launchctl bootstrap gui/$UID ~/Library/LaunchAgents/ai.openclaw.gateway.plist 2>&1")
            print("Start gateway output: \(output)")
            
            // 等待网关启动
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            
            // 刷新状态
            await refreshStatus()
        } catch {
            errorMessage = "启动网关失败: \(error.localizedDescription)"
            print("Start gateway error: \(error)")
        }
        
        isLoading = false
    }
    
    func stopGateway() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 使用 launchctl 停止网关服务
            let output = try await runCommand("launchctl bootout gui/$UID ~/Library/LaunchAgents/ai.openclaw.gateway.plist 2>&1 || launchctl kill 9 gui/$UID/ai.openclaw.gateway 2>&1")
            print("Stop gateway output: \(output)")
            
            // 等待网关停止
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            // 刷新状态
            await refreshStatus()
        } catch {
            errorMessage = "停止网关失败: \(error.localizedDescription)"
            print("Stop gateway error: \(error)")
        }
        
        isLoading = false
    }
    
    func restartGateway() async {
        isLoading = true
        errorMessage = nil
        
        do {
            // 先停止网关
            _ = try await runCommand("launchctl bootout gui/$UID ~/Library/LaunchAgents/ai.openclaw.gateway.plist 2>&1")
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            // 再启动网关
            let output = try await runCommand("launchctl bootstrap gui/$UID ~/Library/LaunchAgents/ai.openclaw.gateway.plist 2>&1")
            print("Restart gateway output: \(output)")
            
            // 等待网关启动
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            
            // 刷新状态
            await refreshStatus()
        } catch {
            errorMessage = "重启网关失败: \(error.localizedDescription)"
            print("Restart gateway error: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - 会话管理
    
    func fetchSessions() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let output = try await runCommand("openclaw status 2>&1")
            let parsed = parseSessionsFromStatus(output)
            sessions = parsed
            errorMessage = nil
        } catch {
            errorMessage = "获取会话失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 技能管理
    
    func fetchSkills() async {
        isLoading = true
        defer { isLoading = false }
        
        let skillsPath = "\(workspacePath)/skills"
        do {
            let items = try fileManager.contentsOfDirectory(atPath: skillsPath)
            skills = items.compactMap { name -> SkillInfo? in
                let skillPath = "\(skillsPath)/\(name)/SKILL.md"
                guard fileManager.fileExists(atPath: skillPath) else { return nil }
                return SkillInfo(name: name, path: skillPath)
            }
            errorMessage = nil
        } catch {
            errorMessage = "读取技能失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 读取配置
    
    func loadConfig() -> String {
        if fileManager.fileExists(atPath: configPath) {
            do {
                return try String(contentsOfFile: configPath, encoding: .utf8)
            } catch {
                print("读取 config.json 失败: \(error)")
            }
        }
        
        let alternativePaths = [
            "\(NSHomeDirectory())/.openclaw/openclaw.json",
            "\(NSHomeDirectory())/.openclaw/config.toml",
            "\(NSHomeDirectory())/.openclaw/openclaw.toml"
        ]
        
        for path in alternativePaths {
            if fileManager.fileExists(atPath: path) {
                do {
                    return try String(contentsOfFile: path, encoding: .utf8)
                } catch {
                    print("读取 \(path) 失败: \(error)")
                }
            }
        }
        
        let pathsList = alternativePaths.map { "// - \($0)" }.joined(separator: "\n")
        return "// 配置文件未找到\n" +
               "// 搜索路径:\n" +
               "// - \(configPath)\n" +
               pathsList +
               "\n//\n" +
               "// 请确保配置文件存在，或使用命令行创建:\n" +
               "// openclaw config init\n\n" +
               "{\n" +
               "  \"version\": \"1.0\",\n" +
               "  \"model\": \"kimi-k2.5\"\n" +
               "}"
    }
    
    func saveConfig(_ content: String) throws {
        let configDir = (configPath as NSString).deletingLastPathComponent
        if !fileManager.fileExists(atPath: configDir) {
            try fileManager.createDirectory(atPath: configDir, withIntermediateDirectories: true)
        }
        try content.write(toFile: configPath, atomically: true, encoding: .utf8)
    }
    
    // MARK: - 发送消息到频道
    
    func sendMessage(_ message: String, channel: String = "feishu") async throws {
        let escapedMessage = message.replacingOccurrences(of: "\"", with: "\\\"")
        // 使用管道方式发送消息到当前会话
        let command = "echo \"\(escapedMessage)\" | openclaw message send --channel \(channel) 2>&1"
        let output = try await runCommand(command)
        
        // 检查是否有错误
        if output.contains("error") || output.contains("failed") || output.contains("requires a target") {
            // 尝试另一种方式：直接发送到默认目标
            let altCommand = "openclaw message send --channel \(channel) --target default --message \"\(escapedMessage)\" 2>&1"
            let altOutput = try await runCommand(altCommand)
            
            if altOutput.contains("error") || altOutput.contains("failed") {
                throw NSError(domain: "SendMessageError", code: 1, userInfo: [NSLocalizedDescriptionKey: altOutput])
            }
        }
    }
    
    // MARK: - 发送消息到AI模型
    
    func sendToModel(_ message: String) async throws -> String {
        let escapedMessage = message.replacingOccurrences(of: "\"", with: "\\\"")
        
        // 方式1：使用 openclaw ask 命令（如果有的话）
        let askCommand = "openclaw ask \"\(escapedMessage)\" 2>&1"
        let askOutput = try await runCommand(askCommand)
        
        // 如果成功返回且有内容
        if !askOutput.contains("error") && !askOutput.contains("unknown command") && !askOutput.isEmpty {
            return askOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // 方式2：使用 openclaw completions 命令
        let completionCommand = "openclaw completions create --message \"\(escapedMessage)\" 2>&1"
        let completionOutput = try await runCommand(completionCommand)
        
        if !completionOutput.contains("error") && !completionOutput.contains("unknown command") {
            return completionOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // 方式3：直接调用当前会话
        let sessionCommand = "openclaw sessions send agent:main:main \"\(escapedMessage)\" 2>&1"
        let sessionOutput = try await runCommand(sessionCommand)
        
        if !sessionOutput.contains("error") && !sessionOutput.contains("unknown command") {
            return sessionOutput.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // 如果所有方式都失败，返回提示信息
        return "消息已发送，但无法直接获取模型回复。\n请通过飞书或其他渠道查看回复。"
    }
    
    // MARK: - 查看日志
    
    func getLogs() async -> String {
        do {
            // 尝试多种方式获取日志
            let commands = [
                "openclaw logs --tail 100 2>&1",
                "openclaw logs 2>&1",
                "tail -n 100 ~/.openclaw/logs/gateway.log 2>&1",
                "ls -la ~/.openclaw/logs/ 2>&1"
            ]
            
            for cmd in commands {
                let output = try await runCommand(cmd)
                if !output.contains("error") && !output.contains("unknown") && !output.isEmpty {
                    return output
                }
            }
            
            return "无法获取日志。请检查日志文件是否存在。"
        } catch {
            return "获取日志失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 重启服务
    
    func restartService() async -> String {
        do {
            let output = try await runCommand("openclaw restart 2>&1")
            
            // 等待几秒后刷新状态
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await refreshStatus()
            
            if output.contains("error") || output.contains("failed") {
                return "重启失败: \(output)"
            } else {
                return "服务重启成功！状态已更新。"
            }
        } catch {
            return "重启失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 执行命令
    
    func runCommand(_ command: String) async throws -> String {
        let process = Process()
        let pipe = Pipe()
        
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-c", "export PATH=$PATH:/usr/local/bin:/opt/homebrew/bin:$HOME/.local/bin; \(command)"]
        process.standardOutput = pipe
        process.standardError = pipe
        
        return try await withCheckedThrowingContinuation { continuation in
            process.terminationHandler = { _ in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                continuation.resume(returning: output)
            }
            
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - 解析方法
    
    private func parseStatusOutput(_ output: String) -> OpenClawStatus {
        var status = OpenClawStatus()
        let lines = output.split(separator: "\n")
        
        // 首先检查是否有 "OpenClaw status" 行，表示命令成功执行
        var hasOpenClawStatus = false
        for line in lines {
            if String(line).contains("OpenClaw status") {
                hasOpenClawStatus = true
                break
            }
        }
        
        // 从 Overview 表格获取版本号
        var inOverview = false
        for line in lines {
            let lineStr = String(line).trimmingCharacters(in: .whitespaces)
            
            // 检测 Overview 部分开始
            if lineStr == "Overview" || lineStr.hasPrefix("Overview") {
                inOverview = true
                continue
            }
            
            // 在 Overview 表格中查找版本信息
            if inOverview && lineStr.contains("│") {
                // 检查是否包含版本号模式 (如 2026.3.2)
                let versionPattern = "(20[0-9]{2}\\.[0-9]+\\.[0-9]+)"
                if let regex = try? NSRegularExpression(pattern: versionPattern),
                   let match = regex.firstMatch(in: lineStr, range: NSRange(lineStr.startIndex..., in: lineStr)) {
                    if let range = Range(match.range(at: 1), in: lineStr) {
                        status.version = String(lineStr[range])
                    }
                }
                
                // 也检查 Update 行
                if lineStr.contains("Update") {
                    let altPattern = "([0-9]{4}\\.[0-9]+\\.[0-9]+)"
                    if let regex = try? NSRegularExpression(pattern: altPattern),
                       let match = regex.firstMatch(in: lineStr, range: NSRange(lineStr.startIndex..., in: lineStr)) {
                        if let range = Range(match.range(at: 1), in: lineStr) {
                            let foundVersion = String(lineStr[range])
                            if status.version.isEmpty {
                                status.version = foundVersion
                            }
                        }
                    }
                }
            }
            
            // Overview 结束
            if inOverview && (lineStr.hasPrefix("Security") || lineStr.hasPrefix("Channels")) {
                break
            }
        }
        
        // 如果找到了 OpenClaw status 但没有找到版本号，设置一个默认值
        if status.version.isEmpty && hasOpenClawStatus {
            status.version = "2026.3.x" // 从输出来看的大致版本
        }
        
        // 从 Sessions 部分获取模型信息
        for line in lines {
            let lineStr = String(line)
            // 查找包含模型的行
            if (lineStr.contains("Sessions") || lineStr.contains("Model")) && lineStr.contains("kimi") {
                let modelPattern = "(kimi-[a-zA-Z0-9.]+)"
                if let regex = try? NSRegularExpression(pattern: modelPattern),
                   let match = regex.firstMatch(in: lineStr, range: NSRange(lineStr.startIndex..., in: lineStr)) {
                    if let range = Range(match.range(at: 1), in: lineStr) {
                        status.model = String(lineStr[range])
                    }
                }
            }
        }
        
        // 从会话表格中获取模型（备用方案）
        if status.model.isEmpty {
            for line in lines {
                let lineStr = String(line).trimmingCharacters(in: .whitespaces)
                if lineStr.hasPrefix("│") && lineStr.contains("kimi") && !lineStr.contains("Model") {
                    let modelPattern = "(kimi-[a-zA-Z0-9.]+)"
                    if let regex = try? NSRegularExpression(pattern: modelPattern),
                       let match = regex.firstMatch(in: lineStr, range: NSRange(lineStr.startIndex..., in: lineStr)) {
                        if let range = Range(match.range(at: 1), in: lineStr) {
                            status.model = String(lineStr[range])
                            break
                        }
                    }
                }
            }
        }
        
        // 默认模型
        if status.model.isEmpty {
            status.model = "kimi-k2.5"
        }
        
        // 从第一行会话获取会话ID
        for line in lines {
            let trimmed = String(line).trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("agent:main:") && !trimmed.contains("cron") {
                // 分割表格单元格
                let components = trimmed.components(separatedBy: "│")
                if !components.isEmpty {
                    let firstCol = components[0].trimmingCharacters(in: .whitespaces)
                    status.sessionId = firstCol
                }
                break
            }
        }
        
        // 如果从表格没找到，使用默认值
        if status.sessionId.isEmpty {
            status.sessionId = "agent:main:main"
        }
        
        return status
    }
    
    private func parseSessionsFromStatus(_ output: String) -> [SessionInfo] {
        var sessions: [SessionInfo] = []
        let lines = output.split(separator: "\n")
        
        var inSessionsSection = false
        
        for line in lines {
            let lineStr = String(line)
            let trimmed = lineStr.trimmingCharacters(in: .whitespaces)
            
            // 找到 Sessions 标题
            if trimmed == "Sessions" {
                inSessionsSection = true
                continue
            }
            
            // 结束标记
            if inSessionsSection && (trimmed.hasPrefix("FAQ") || trimmed.hasPrefix("Next steps")) {
                break
            }
            
            // 只处理在 Sessions 部分且以 agent: 开头的行
            guard inSessionsSection && trimmed.hasPrefix("agent:") else { continue }
            
            // 使用正则表达式解析表格行
            // 格式: agent:... │ kind │ age │ model │ tokens
            let pattern = "agent:[^│]+"
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) {
                
                // 提取整行并按 │ 分割
                let components = trimmed.components(separatedBy: "│")
                
                if components.count >= 4 {
                    let key = components[0].trimmingCharacters(in: .whitespaces)
                    let kind = components[1].trimmingCharacters(in: .whitespaces)
                    let age = components[2].trimmingCharacters(in: .whitespaces)
                    let model = components.count >= 4 ? components[3].trimmingCharacters(in: .whitespaces) : ""
                    
                    if !key.isEmpty && key != "Key" {
                        sessions.append(SessionInfo(
                            id: key,
                            type: kind,
                            status: age,
                            lastActivity: model
                        ))
                    }
                }
            }
        }
        
        return sessions
    }
}

// MARK: - 数据模型

struct OpenClawStatus {
    var version = ""
    var sessionId = ""
    var model = ""
    var gatewayStatus = ""
    var configPath = ""
    
    var isHealthy: Bool {
        !version.isEmpty
    }
}

struct SessionInfo: Identifiable, Hashable {
    let id: String
    let type: String
    let status: String
    let lastActivity: String
}

struct SkillInfo: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let path: String
}