//
//  TerminalView.swift
//  终端视图
//

import SwiftUI

struct TerminalView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var commandText = ""
    @State private var outputText = ""
    @State private var commandHistory: [String] = []
    @State private var historyIndex = -1
    @State private var isRunning = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 标题栏
            HStack {
                Text("终端")
                    .font(.headline)
                Spacer()
                Button("清除") {
                    outputText = ""
                }
                .disabled(outputText.isEmpty)
            }
            .padding()
            
            Divider()
            
            // 输出区域
            ScrollView {
                Text(outputText)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textSelection(.enabled)
            }
            .background(Color.black.opacity(0.05))
            
            Divider()
            
            // 命令输入
            HStack(spacing: 12) {
                Text("$")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.green)
                
                TextField("输入命令...", text: $commandText)
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .onSubmit(runCommand)
                    .disabled(isRunning)
                
                if isRunning {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Button(action: runCommand) {
                        Image(systemName: "return")
                    }
                    .disabled(commandText.isEmpty)
                    .keyboardShortcut(.return, modifiers: [.command])
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
        }
    }
    
    private func runCommand() {
        guard !commandText.isEmpty else { return }
        
        let command = commandText
        commandHistory.append(command)
        historyIndex = commandHistory.count
        
        outputText += "\n$ \(command)\n"
        commandText = ""
        isRunning = true
        
        Task {
            do {
                let result = try await runShellCommand(command)
                await MainActor.run {
                    outputText += result
                    isRunning = false
                }
            } catch {
                await MainActor.run {
                    outputText += "错误: \(error.localizedDescription)\n"
                    isRunning = false
                }
            }
        }
    }
    
    private func runShellCommand(_ command: String) async throws -> String {
        let process = Process()
        let pipe = Pipe()
        
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-c", "cd \(NSHomeDirectory())/.openclaw/workspace && \(command)"]
        process.standardOutput = pipe
        process.standardError = pipe
        
        return try await withCheckedThrowingContinuation { continuation in
            process.terminationHandler = { process in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                
                if process.terminationStatus == 0 {
                    continuation.resume(returning: output)
                } else {
                    continuation.resume(returning: output + "\n[退出码: \(process.terminationStatus)]\n")
                }
            }
            
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}