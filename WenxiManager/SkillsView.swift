//
//  SkillsView.swift
//  技能管理视图 - 修复版
//

import SwiftUI

struct SkillsView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var selectedSkill: SkillInfo?
    @State private var skillContent = ""
    
    var body: some View {
        NavigationSplitView {
            VStack {
                if viewModel.isLoading && viewModel.skills.isEmpty {
                    ProgressView()
                        .frame(maxHeight: .infinity)
                } else if viewModel.skills.isEmpty {
                    // 空状态提示
                    ContentUnavailableView {
                        Label("暂无技能", systemImage: "puzzlepiece.slash")
                    } description: {
                        Text("技能目录为空\n技能文件应位于 ~/.openclaw/workspace/skills/")
                            .multilineTextAlignment(.center)
                    } actions: {
                        Button("刷新") {
                            Task {
                                await viewModel.fetchSkills()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List(viewModel.skills, selection: $selectedSkill) { skill in
                        HStack {
                            Image(systemName: "puzzlepiece.fill")
                                .foregroundColor(.orange)
                            Text(skill.name)
                        }
                        .tag(skill)
                    }
                }
            }
            .navigationTitle("已安装技能 (\(viewModel.skills.count))")
            .toolbar {
                ToolbarItem {
                    Button(action: {
                        Task {
                            await viewModel.fetchSkills()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        } detail: {
            VStack(spacing: 0) {
                if let skill = selectedSkill {
                    HStack {
                        Text(skill.path)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button("在 Finder 中显示") {
                            NSWorkspace.shared.selectFile(skill.path, inFileViewerRootedAtPath: "")
                        }
                    }
                    .padding()
                    
                    Divider()
                    
                    ScrollView {
                        Text(skillContent)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                    .task {
                        loadSkillContent(skill)
                    }
                } else {
                    ContentUnavailableView {
                        Label("选择技能", systemImage: "puzzlepiece")
                    } description: {
                        Text(viewModel.skills.isEmpty ? 
                             "技能目录为空" : 
                             "从左侧选择一个技能查看详情")
                    }
                }
            }
        }
        .task {
            await viewModel.fetchSkills()
        }
    }
    
    private func loadSkillContent(_ skill: SkillInfo) {
        do {
            skillContent = try String(contentsOfFile: skill.path, encoding: .utf8)
        } catch {
            skillContent = "无法读取技能文件: \(error.localizedDescription)"
        }
    }
}