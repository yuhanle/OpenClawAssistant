//
//  ContentView.swift
//  主界面
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var selectedTab: SidebarItem = .dashboard
    
    var body: some View {
        NavigationSplitView {
            Sidebar(selectedTab: $selectedTab)
                .frame(minWidth: 200)
        } detail: {
            Group {
                switch selectedTab {
                case .dashboard:
                    DashboardView(viewModel: viewModel)
                case .memory:
                    MemoryManagementView()
                case .chat:
                    QuickChatView(viewModel: viewModel)
                case .sessions:
                    SessionsView(viewModel: viewModel)
                case .config:
                    ConfigView(viewModel: viewModel)
                case .skills:
                    SkillsView(viewModel: viewModel)
                case .terminal:
                    TerminalView(viewModel: viewModel)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("呱呱AI 🐸")
                    .font(.headline)
            }
        }
    }
}

// MARK: - 侧边栏

enum SidebarItem: String, CaseIterable, Identifiable {
    case dashboard = "仪表盘"
    case memory = "记忆管理"
    case chat = "快速对话"
    case sessions = "会话历史"
    case skills = "技能管理"
    case config = "配置设置"
    case terminal = "终端"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .dashboard: return "gauge.with.dots.needle.67percent"
        case .memory: return "brain.head.profile"
        case .chat: return "message.fill"
        case .sessions: return "clock.arrow.circlepath"
        case .skills: return "puzzlepiece.fill"
        case .config: return "gearshape.fill"
        case .terminal: return "terminal.fill"
        }
    }
}

struct Sidebar: View {
    @Binding var selectedTab: SidebarItem
    
    var body: some View {
        List(SidebarItem.allCases, selection: $selectedTab) { item in
            Label(item.rawValue, systemImage: item.icon)
                .tag(item)
        }
        .navigationTitle("文希")
    }
}