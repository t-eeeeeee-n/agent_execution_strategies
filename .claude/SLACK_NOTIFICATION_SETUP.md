# Claude Code Slack Notification Setup

このドキュメントでは、Claude Codeの完了時にSlack通知を送信するhookの設定方法を説明します。

## 概要

Claude Codeのセッション終了時やタスク完了時に、自動的にSlackに通知を送信するシステムです。

## ファイル構成

- `slack_notify.sh` - 汎用Slack通知スクリプト（.envファイル対応）
- `.claude/settings.local.json` - Claude Code hook設定ファイル
- `.env.example` - 環境変数設定テンプレート
- `.env` - 実際の環境変数設定（.gitignoreで除外）
- `.gitignore` - Git除外ファイル設定

## セットアップ手順

### 1. Slack Webhook URLの取得

1. Slackワークスペースにアクセス
2. **Apps** → **Incoming Webhooks** を検索・追加
3. 通知を送信したいチャンネルを選択
4. Webhook URLをコピー（例：`https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX`）

### 2. 環境変数の設定

#### 方法1: .envファイルを使用 (推奨)

1. `.env.example`を`.env`にコピー：
   ```bash
   cp .env.example .env
   ```

2. `.env`ファイルを編集：
   ```bash
   # Slack Notification Configuration
   SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL
   CLAUDE_PROJECT_NAME=your-project-name  # オプション
   ```

#### 方法2: 環境変数を直接設定

```bash
export SLACK_WEBHOOK_URL='https://hooks.slack.com/services/YOUR/WEBHOOK/URL'
```

#### 方法3: 永続的な環境変数設定
`.bashrc` または `.profile` ファイルに追加：
```bash
echo 'export SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"' >> ~/.bashrc
source ~/.bashrc
```

### 3. スクリプトを実行可能にする

```bash
chmod +x slack_notify.sh
```

### 4. 動作確認

```bash
# 基本テスト（.envファイルから設定を読み込み）
./slack_notify.sh

# カスタムメッセージテスト
./slack_notify.sh "SessionEnd" "テスト通知" "success"

# ヘルプ表示
./slack_notify.sh --help

# 環境変数の確認
echo $SLACK_WEBHOOK_URL
```

## hook設定の詳細

`.claude/settings.local.json` の hooks 設定：

```json
{
  "hooks": {
    "SessionEnd": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "./slack_notify.sh SessionEnd \"Claude Code session finished\" success"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "./slack_notify.sh TaskCompleted \"Claude Code task completed\" success"
          }
        ]
      }
    ]
  }
}
```

## 通知イベント

| イベント | 説明 | 実行タイミング |
|---------|------|-------------|
| `SessionEnd` | セッション終了時 | Claude Codeセッションが終了したとき |
| `Stop` | タスク完了時 | Claude Codeのタスクが完了したとき |

## スクリプトの使用方法

### 基本使用法
```bash
./slack_notify.sh [event_type] [message] [status]
```

### パラメータ

- `event_type` - イベントタイプ（デフォルト：TaskCompleted）
- `message` - 通知メッセージ（デフォルト：Claude Code task completed）
- `status` - ステータス（success/warning/error、デフォルト：success）

### 使用例

```bash
# デフォルト通知
./slack_notify.sh

# カスタムメッセージ
./slack_notify.sh "TaskCompleted" "デプロイが完了しました" "success"

# エラー通知
./slack_notify.sh "Error" "ビルドに失敗しました" "error"

# 警告通知
./slack_notify.sh "Warning" "テストでwarningが発生しました" "warning"
```

## 環境変数

| 変数名 | 説明 | 必須 |
|-------|------|------|
| `SLACK_WEBHOOK_URL` | Slack Webhook URL | ✅ 必須 |
| `CLAUDE_PROJECT_NAME` | プロジェクト名をオーバーライド | オプション |

## 他のプロジェクトでの使用

### 1. ファイルをコピー
```bash
# 必要なファイルをコピー
cp slack_notify.sh /path/to/other/project/
cp .env.example /path/to/other/project/
cp .gitignore /path/to/other/project/  # 必要に応じて

# 設定をコピー（.claude/settings.local.json の hooks 部分のみ）
```

### 2. 環境変数を設定
```bash
cd /path/to/other/project/
cp .env.example .env
# .envファイルを編集してWebhook URLを設定
```

### 3. 実行権限を付与
```bash
chmod +x /path/to/other/project/slack_notify.sh
```

## 通知メッセージの構成

通知には以下の情報が含まれます：

- **Event** - イベントタイプ
- **Status** - 実行ステータス
- **Message** - カスタムメッセージ
- **Project** - プロジェクト名
- **Directory** - 実行ディレクトリ
- **Timestamp** - 実行時刻

## トラブルシューティング

### よくある問題

#### 1. 環境変数が設定されていない
```
Error: SLACK_WEBHOOK_URL environment variable not set
```
→ `.env`ファイルを作成するか、環境変数を設定してください

#### 2. curlが見つからない
```
Error: curl is not installed or not available in PATH
```
→ curlをインストールするか、パスを確認してください

#### 3. 権限エラー
```
Permission denied: ./slack_notify.sh
```
→ `chmod +x slack_notify.sh` で実行権限を付与してください

### デバッグ方法

1. **環境変数の確認**
   ```bash
   # .envファイルの確認
   cat .env

   # 環境変数が読み込まれているか確認
   echo $SLACK_WEBHOOK_URL
   ```

2. **手動実行テスト**
   ```bash
   ./slack_notify.sh "Test" "手動テスト" "success"
   ```

3. **curlの直接テスト**
   ```bash
   curl -X POST -H 'Content-type: application/json' \
     --data '{"text":"テスト通知"}' \
     $SLACK_WEBHOOK_URL
   ```

## カスタマイズ

### 追加のhookイベント

他のイベントにも通知を追加できます：

```json
"PreToolUse": [
  {
    "hooks": [
      {
        "type": "command",
        "command": "./slack_notify.sh PreToolUse \"ツール実行開始\" warning"
      }
    ]
  }
],
"SessionStart": [
  {
    "hooks": [
      {
        "type": "command",
        "command": "./slack_notify.sh SessionStart \"Claude Codeセッション開始\" success"
      }
    ]
  }
]
```

### スクリプトのカスタマイズ

`slack_notify.sh` をプロジェクトのニーズに合わせて修正できます：

- 追加の環境変数
- 異なる通知フォーマット
- 複数のチャンネルへの送信
- 条件付き通知

## セキュリティ注意事項

- Webhook URLは機密情報です。**絶対にリポジトリにコミットしないでください**
- `.env`ファイルは`.gitignore`に含まれているため、Gitで管理されません
- `.env.example`はコミットしても問題ありません（実際のURLは含まれていません）
- チーム内でWebhook URLを共有する場合は、セキュアな方法を使用してください
- 本番環境では適切なアクセス制御を設定してください