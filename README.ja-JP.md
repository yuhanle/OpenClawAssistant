# 呱呱AI 🐸

OpenClawサービスとAIアシスタント「呱呱AI」を管理するためのMacアプリケーションです。

![](./dashboard.png)

## ✅ ビルド状況

**現在の状態：ビルド成功！**

アプリはコンパイルされ、以下の場所にあります：`~/Projects/WenxiManager/build/Debug/呱呱AI.app`

## 🚀 クイックスタート

### 方法1：直接実行（推奨）

```bash
open ~/Projects/WenxiManager/build/Debug/呱呱AI.app
```

### 方法2：アプリケーションフォルダにコピー

```bash
cp -R ~/Projects/WenxiManager/build/Debug/呱呱AI.app /Applications/
# 次にLaunchpadから「呱呱AI」を開きます
```

### 方法3：Xcodeで開発する

```bash
cd ~/Projects/WenxiManager
open WenxiManager.xcodeproj
```

## ✨ 機能

### 📊 ダッシュボード
- リアルタイムのOpenClawシステムステータス
- 現在のモデル、バージョン、セッションIDの表示
- ゲートウェイステータス監視（起動/停止/再起動）

### 📝 メモリ管理
- MEMORY.md、SOUL.md、USER.mdなどのコアファイルの閲覧と編集
- 日次メモリファイルの表示（memory/YYYY-MM-DD.md）
- 内蔵Markdownエディタ

### 💬 クイックチャット
- OpenClawサービスに直接メッセージを送信
- 複数チャンネルのサポート（Feishu、Telegram、Discord）
- ローカルチャット履歴の保存

### 📜 セッション履歴
- すべてのセッションリストの表示
- セッションタイプ、ステータス、最終アクティブ時間の表示

### 🛠️ スキル管理
- インストールされたスキルリストの表示
- SKILL.mdファイルの読み取り
- スキルディレクトリのクイックオープン

### ⚙️ 設定
- OpenClaw設定ファイルの編集
- 変更後のサービス再起動の通知

### 💻 ターミナル
- 内蔵コマンドラインターミナル
- OpenClawコマンドのクイック実行
- コマンド履歴

## 📸 アプリのスクリーンショット

アプリインターフェースはmacOSネイティブスタイルデザインを採用しています：
- 🎨 美しいアプリアイコン（🐸 カエルテーマ）
- 🌙 ダークモードサポート
- 📐 モダンなSwiftUIインターフェース
- ⌨️ フルキーボードショートカットサポート

## ⌨️ キーボードショートカット

| ショートカット | 機能 |
|----------------|------|
| `Cmd + R` | ステータスの更新 |
| `Cmd + N` | 新しいメッセージの送信 |
| `Cmd + Return` | メッセージの送信/コマンドの実行 |

## 📁 プロジェクト構造

```
WenxiManager/
├── WenxiManager/
│   ├── WenxiManagerApp.swift      # アプリエントリーポイント
│   ├── ContentView.swift          # メインインターフェースレイアウト
│   ├── AppViewModel.swift         # アプリ状態管理
│   ├── DashboardView.swift        # ダッシュボードビュー
│   ├── MemoryManagementView.swift # メモリ管理ビュー
│   ├── QuickChatView.swift        # クイックチャットビュー
│   ├── SessionsView.swift         # セッション履歴ビュー
│   ├── ConfigView.swift           # 設定ビュー
│   ├── SkillsView.swift           # スキル管理ビュー
│   ├── TerminalView.swift         # ターミナルビュー
│   ├── Assets.xcassets/           # アプリリソース
│   └── WenxiManager.entitlements  # サンドボックス権限
├── WenxiManager.xcodeproj/        # Xcodeプロジェクト
├── build/                         # ビルド出力
│   └── Debug/
│       └── 呱呱AI.app             # コンパイル済みアプリ ✅
├── build.sh                       # ビルドスクリプト
├── generate_icons.sh              # アイコン生成スクリプト
├── launch.sh                      # 起動スクリプト
└── README.ja-JP.md               # このファイル
```

## 🛠️ 開発者情報

### 再ビルド

```bash
cd ~/Projects/WenxiManager
./build.sh
```

### 新しいアイコンの生成

```bash
cd ~/Projects/WenxiManager
./generate_icons.sh
```

## ⚠️ 注意事項

- アプリは設定とメモリファイルを読み取るために `~/.openclaw/` ディレクトリへのアクセスが必要です
- メッセージ送信などの一部の機能はOpenClawゲートウェイが実行中である必要があります
- 初回使用時にはシステム設定 > プライバシーとセキュリティでアプリの実行を許可する必要がある場合があります

## 📝 変更ログ

### v1.0.0
- ✅ 初回リリース
- ✅ 完全なダッシュボード機能
- ✅ メモリファイル管理
- ✅ クイックチャット機能
- ✅ セッション履歴表示
- ✅ スキル管理
- ✅ 内蔵ターミナル
- ✅ 美しいカエルテーマアイコン

## 🐸 呱呱AIについて

このアプリは、設定、メモリファイル、AIアシスタント「呱呱AI」との会話を含むOpenClawサービスの管理に役立ちます。

---

Made with ❤️

---

## 🌍 その他の言語

- [English](./README.md)
- [简体中文 (簡体字中国語)](./README.zh-CN.md)
- [한국어 (韓国語)](./README.ko-KR.md)
