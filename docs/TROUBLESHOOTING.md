# トラブルシューティングガイド

Headroom セットアップと使用時のよくある問題と解決方法。

## インストール関連の問題

### Python 3.10 以上が見つからない

**エラー:**
```
ERROR: Headroom requires Python 3.10 or higher
```

**解決方法:**

```bash
# Python バージョン確認
python3 --version

# Python 3.13 をインストール（推奨）
# macOS
brew install python@3.13

# Linux
sudo apt-get install python3.13

# Windows
# https://www.python.org/downloads/ からダウンロード

# 特定バージョン使用
pipx install --python python3.13 "headroom-ai[proxy]"
```

### Claude Code が見つからない

**エラー:**
```
Error: 'claude' not found in PATH
```

**解決方法:**

```bash
# Claude Code をインストール
npm install -g @anthropic-ai/claude

# インストール確認
which claude
claude --version
```

### Pip インストール失敗

**エラー（Windows）:**
```
error: Microsoft Visual C++ 14.0 or greater is required
```

**解決方法:**

Windows の場合、[Microsoft C++ Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/) をインストールしてください。

または:

```bash
pip install --only-binary :all: headroom-ai[proxy]
```

## API キー関連の問題

### ANTHROPIC_API_KEY が設定されていない

**エラー:**
```
AuthenticationError: API key not provided
```

**解決方法:**

```bash
# 一時的に設定
export ANTHROPIC_API_KEY='sk-ant-あなたのキー'

# または恒久的に設定
# macOS/Linux: ~/.zshrc や ~/.bashrc に追加
echo "export ANTHROPIC_API_KEY='sk-ant-あなたのキー'" >> ~/.zshrc
source ~/.zshrc

# Windows (PowerShell)
$env:ANTHROPIC_API_KEY='sk-ant-あなたのキー'
# 恒久的: 環境変数設定で設定
```

### API キーが無効

**エラー:**
```
AuthenticationError: Invalid API key provided
```

**解決方法:**

1. https://console.anthropic.com/ で API キーを確認
2. キーが `sk-ant-` で始まっているか確認
3. キーの前後に余分なスペースがないか確認
4. キーがアクティブか確認

## 起動関連の問題

### ポート 8787 がすでに使用中

**エラー:**
```
Error: Address already in use
```

**解決方法:**

```bash
# 別のポートを使用
headroom wrap claude --port 9999

# または現在のプロセス終了
# macOS/Linux
lsof -i :8787
kill -9 <PID>

# Windows
netstat -ano | findstr :8787
taskkill /PID <PID> /F
```

### 起動時にメモリ不足

**エラー:**
```
MemoryError: Unable to allocate memory
```

**解決方法（8GB RAM の場合）:**

1. 不要なアプリを閉じる
2. 設定ファイルでモデルメモリを削減:

```toml
[memory]
max_model_memory = 1024  # 2048 から 1024 に削減

[compression]
algorithms = ["smart_crusher", "code_compressor"]  # kompress_base を除外
```

3. 軽量版を使用:

```bash
pip install headroom-ai[proxy]  # [all] ではなく
```

### プロキシが起動しない

**エラー:**
```
Failed to start proxy server
```

**解決方法:**

```bash
# 詳細モードで起動
headroom proxy --port 8787 -v

# ポート利用状況確認
# macOS/Linux
lsof -i :8787

# 別のポート試す
headroom wrap claude --port 9999
```

## 実行時の問題

### Claude Code が Headroom を使用していない

**問題:**
Claude が起動するが、Headroom が圧縮していない。

**解決方法:**

```bash
# wrap コマンド使用
headroom wrap claude

# または恒久的セットアップ
headroom init claude
headroom install apply

# ANTHROPIC_BASE_URL 設定確認
echo $ANTHROPIC_BASE_URL
# 表示: http://localhost:8787
```

### 圧縮が実行されていない

**問題:**
トークン数が変わらない。

**解決方法:**

```bash
# プロキシが動作しているか確認
curl http://localhost:8787/health

# デバッグログを有効
export HEADROOM_LOG_LEVEL=debug
headroom wrap claude -v

# ログを確認
tail -f .headroom/headroom.log

# 設定ファイルで閾値を確認
# .headroom/config.toml:
smart_crusher_threshold = 500  # 必要に応じて調整
```

### CPU 使用率が高い

**問題:**
Headroom が CPU をたくさん使う。

**解決方法:**

1. 圧縮アルゴリズムを削減:

```toml
[compression]
algorithms = ["smart_crusher"]  # 他を除外
```

2. 閾値を上げる:

```toml
smart_crusher_threshold = 2000  # 大きなインプットのみ圧縮
```

3. コードグラフを無効:

```bash
headroom wrap claude --no-code-graph
```

## 設定関連の問題

### 設定ファイルが見つからない

**解決方法:**

Headroom はデフォルト値を使用します。設定ファイルを作成:

```bash
mkdir -p .headroom
cp .headroom/config.example.toml .headroom/config.toml
```

### 設定ファイル構文エラー

**エラー:**
```
Error parsing config: TOML parse error
```

**解決方法:**

1. TOML 構文を確認（オンラインバリデーター使用）
2. 引用符・括弧を確認
3. 特殊文字コメントを削除
4. config.example.toml をテンプレートに使用

## パフォーマンス関連の問題

### 圧縮が遅い

**解決方法:**

1. ML モデルを無効:

```toml
algorithms = ["smart_crusher", "code_compressor"]
```

2. 閾値を上げる:

```toml
smart_crusher_threshold = 2000
```

3. キャッシュアライメント有効:

```toml
cache_alignment = true
rolling_window = true
```

### ストレージが大きくなりすぎ

**解決方法:**

ストレージデータをクリーンアップ:

```bash
# 古いストレージ削除
rm -rf .headroom/storage

# または ストレージを無効化
# config.toml:
store_originals = false
```

## ヘルプが必要な場合

### ログを確認

```bash
# 最新ログ表示
tail -100 .headroom/headroom.log

# リアルタイムログ監視
tail -f .headroom/headroom.log
```

### 詳細出力

```bash
headroom wrap claude -v
```

### システム情報

問題解決に必要な情報:

```bash
# Python とパッケージ
python3 --version
pip show headroom-ai

# システム
uname -a  # macOS/Linux
wmic os get caption  # Windows

# メモリ
free -h  # Linux
vm_stat  # macOS
wmic OS get TotalVisibleMemorySize  # Windows
```

### 問題報告

解決できない場合:

1. [Headroom Issues](https://github.com/chopratejas/headroom/issues) 確認
2. [Discord](https://discord.gg/yRmaUNpsPJ) で質問
3. 詳細なバグレポート作成:
   - 完全なエラーメッセージ
   - config.toml
   - 上記コマンドの出力
   - 再現手順

## その他のリソース

- **公式ドキュメント**: https://headroom-docs.vercel.app/
- **GitHub Issues**: https://github.com/chopratejas/headroom
- **Discord コミュニティ**: https://discord.gg/yRmaUNpsPJ
