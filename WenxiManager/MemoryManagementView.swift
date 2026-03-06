//
//  MemoryManagementView.swift
//  记忆管理视图
//

import SwiftUI

struct MemoryManagementView: View {
    @State private var selectedFile: MemoryFile?
    @State private var files: [MemoryFile] = []
    @State private var fileContent = ""
    @State private var isEditing = false
    @State private var isSaving = false
    @State private var showSaveAlert = false
    
    private let workspacePath = "\(NSHomeDirectory())/.openclaw/workspace"
    
    var body: some View {
        NavigationSplitView {
            // 文件列表
            List(files, selection: $selectedFile) { file in
                Label(file.name, systemImage: file.icon)
                    .tag(file)
            }
            .navigationTitle("记忆文件")
            .toolbar {
                ToolbarItem {
                    Button(action: loadFiles) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        } detail: {
            // 文件内容编辑
            VStack(spacing: 0) {
                if let file = selectedFile {
                    HStack {
                        Text(file.path)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        
                        if isEditing {
                            Button("取消") {
                                isEditing = false
                                loadFileContent(file)
                            }
                            Button("保存") {
                                saveFile(file)
                            }
                            .buttonStyle(.borderedProminent)
                        } else {
                            Button("编辑") {
                                isEditing = true
                            }
                        }
                    }
                    .padding()
                    
                    Divider()
                    
                    if isEditing {
                        TextEditor(text: $fileContent)
                            .font(.system(.body, design: .monospaced))
                            .scrollContentBackground(.hidden)
                    } else {
                        ScrollView {
                            Text(fileContent)
                                .font(.system(.body, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                        }
                    }
                } else {
                    ContentUnavailableView {
                        Label("选择文件", systemImage: "doc.text")
                    } description: {
                        Text("从左侧选择一个记忆文件进行查看或编辑")
                    }
                }
            }
        }
        .onChange(of: selectedFile) { _, newFile in
            if let file = newFile {
                loadFileContent(file)
                isEditing = false
            }
        }
        .task {
            loadFiles()
        }
        .alert("保存成功", isPresented: $showSaveAlert) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("文件已保存")
        }
    }
    
    private func loadFiles() {
        files = []
        
        // 主要记忆文件
        let mainFiles = [
            MemoryFile(name: "MEMORY.md", path: "\(workspacePath)/MEMORY.md", icon: "brain"),
            MemoryFile(name: "SOUL.md", path: "\(workspacePath)/SOUL.md", icon: "sparkles"),
            MemoryFile(name: "USER.md", path: "\(workspacePath)/USER.md", icon: "person"),
            MemoryFile(name: "AGENTS.md", path: "\(workspacePath)/AGENTS.md", icon: "network"),
            MemoryFile(name: "BOOTSTRAP.md", path: "\(workspacePath)/BOOTSTRAP.md", icon: "power"),
            MemoryFile(name: "HEARTBEAT.md", path: "\(workspacePath)/HEARTBEAT.md", icon: "heart"),
        ]
        
        // 检查文件是否存在
        let fm = FileManager.default
        files = mainFiles.filter { fm.fileExists(atPath: $0.path) }
        
        // 加载记忆目录下的文件
        let memoryPath = "\(workspacePath)/memory"
        if let memoryFiles = try? fm.contentsOfDirectory(atPath: memoryPath) {
            for file in memoryFiles where file.hasSuffix(".md") {
                let fullPath = "\(memoryPath)/\(file)"
                files.append(MemoryFile(
                    name: "memory/\(file)",
                    path: fullPath,
                    icon: "doc.text"
                ))
            }
        }
        
        // 按名称排序
        files.sort { $0.name < $1.name }
    }
    
    private func loadFileContent(_ file: MemoryFile) {
        do {
            fileContent = try String(contentsOfFile: file.path, encoding: .utf8)
        } catch {
            fileContent = "无法读取文件: \(error.localizedDescription)"
        }
    }
    
    private func saveFile(_ file: MemoryFile) {
        isSaving = true
        do {
            try fileContent.write(toFile: file.path, atomically: true, encoding: .utf8)
            isEditing = false
            showSaveAlert = true
        } catch {
            fileContent += "\n\n[保存错误: \(error.localizedDescription)]"
        }
        isSaving = false
    }
}

struct MemoryFile: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let path: String
    let icon: String
}