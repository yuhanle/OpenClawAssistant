# 呱呱AI 🐸

OpenClaw 서비스와 AI 어시스턴트「呱呱AI」를 관리하기 위한 Mac 애플리케이션입니다。

![](./dashboard.png)

## ✅ 빌드 상태

**현재 상태：빌드 성공！**

앱이 컴파일되었으며 다음 위치에 있습니다：`~/Projects/WenxiManager/build/Debug/呱呱AI.app`

## 🚀 빠른 시작

### 방법 1：직접 실행（권장）

```bash
open ~/Projects/WenxiManager/build/Debug/呱呱AI.app
```

### 방법 2：애플리케이션 폴더에 복사

```bash
cp -R ~/Projects/WenxiManager/build/Debug/呱呱AI.app /Applications/
# 그런 다음 Launchpad에서「呱呱AI」를 엽니다
```

### 방법 3：Xcode로 개발하기

```bash
cd ~/Projects/WenxiManager
open WenxiManager.xcodeproj
```

## ✨ 기능

### 📊 대시보드
- 실시간 OpenClaw 시스템 상태
- 현재 모델, 버전, 세션 ID 표시
- 게이트웨이 상태 모니터링（시작/중지/재시작）

### 📝 메모리 관리
- MEMORY.md、SOUL.md、USER.md 등의 핵심 파일 탐색 및 편집
- 일일 메모리 파일 표시（memory/YYYY-MM-DD.md）
- 내장 Markdown 편집기

### 💬 빠른 채팅
- OpenClaw 서비스에 직접 메시지 전송
- 여러 채널 지원（Feishu、Telegram、Discord）
- 로컬 채팅 기록 저장

### 📜 세션 기록
- 모든 세션 목록 표시
- 세션 유형, 상태, 마지막 활동 시간 표시

### 🛠️ 스킬 관리
- 설치된 스킬 목록 표시
- SKILL.md 파일 읽기
- 스킬 디렉토리 빠른 열기

### ⚙️ 설정
- OpenClaw 설정 파일 편집
- 변경 후 서비스 재시작 알림

### 💻 터미널
- 내장 명령줄 터미널
- OpenClaw 명령 빠른 실행
- 명령 기록

## 📸 앱 스크린샷

앱 인터페이스는 macOS 네이티브 스타일 디자인을 채택했습니다：
- 🎨 아름다운 앱 아이콘（🐸 개구리 테마）
- 🌙 다크 모드 지원
- 📐 모던한 SwiftUI 인터페이스
- ⌨️ 완전한 키보드 단축키 지원

## ⌨️ 키보드 단축키

| 단축키 | 기능 |
|--------|------|
| `Cmd + R` | 상태 새로고침 |
| `Cmd + N` | 새 메시지 보내기 |
| `Cmd + Return` | 메시지 보내기/명령 실행 |

## 📁 프로젝트 구조

```
WenxiManager/
├── WenxiManager/
│   ├── WenxiManagerApp.swift      # 앱 진입점
│   ├── ContentView.swift          # 메인 인터페이스 레이아웃
│   ├── AppViewModel.swift         # 앱 상태 관리
│   ├── DashboardView.swift        # 대시보드 뷰
│   ├── MemoryManagementView.swift # 메모리 관리 뷰
│   ├── QuickChatView.swift        # 빠른 채팅 뷰
│   ├── SessionsView.swift         # 세션 기록 뷰
│   ├── ConfigView.swift           # 설정 뷰
│   ├── SkillsView.swift           # 스킬 관리 뷰
│   ├── TerminalView.swift         # 터미널 뷰
│   ├── Assets.xcassets/           # 앱 리소스
│   └── WenxiManager.entitlements  # 샌드박스 권한
├── WenxiManager.xcodeproj/        # Xcode 프로젝트
├── build/                         # 빌드 출력
│   └── Debug/
│       └── 呱呱AI.app             # 컴파일된 앱 ✅
├── build.sh                       # 빌드 스크립트
├── generate_icons.sh              # 아이콘 생성 스크립트
├── launch.sh                      # 시작 스크립트
└── README.ko-KR.md               # 이 파일
```

## 🛠️ 개발자 정보

### 재빌드

```bash
cd ~/Projects/WenxiManager
./build.sh
```

### 새 아이콘 생성

```bash
cd ~/Projects/WenxiManager
./generate_icons.sh
```

## ⚠️ 주의사항

- 앱은 설정과 메모리 파일을 읽기 위해 `~/.openclaw/` 디렉토리에 접근해야 합니다
- 메시지 전송 등의 일부 기능은 OpenClaw 게이트웨이가 실행 중이어야 합니다
- 처음 사용할 때 시스템 설정 > 개인 정보 보호 및 보안에서 앱 실행을 허용해야 할 수 있습니다

## 📝 변경 로그

### v1.0.0
- ✅ 최초 릴리스
- ✅ 완전한 대시보드 기능
- ✅ 메모리 파일 관리
- ✅ 빠른 채팅 기능
- ✅ 세션 기록 표시
- ✅ 스킬 관리
- ✅ 내장 터미널
- ✅ 아름다운 개구리 테마 아이콘

## 🐸 呱呱AI에 대하여

이 앱은 설정, 메모리 파일, AI 어시스턴트「呱呱AI」와의 대화를 포함한 OpenClaw 서비스 관리에 도움이 됩니다.

---

Made with ❤️

---

## 🌍 다른 언어

- [English](./README.md)
- [简体中文 (간체 중국어)](./README.zh-CN.md)
- [日本語 (일본어)](./README.ja-JP.md)
