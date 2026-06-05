# Headroom インストールガイド

ステップバイステップでマシンに Headroom をインストール・設定する方法を説明します。

## 必須要件

### システム要件
- **OS**: macOS、Linux、Windows（WSL2）
- **メモリ**: 最小 8GB
- **Python**: 3.10 以上
- **ディスク容量**: 約 500MB

### システムを確認

```bash
# Python バージョン確認
python3 --version

# 利用可能なメモリ確認
# macOS/Linux:
free -h
# または
vm_stat

# Windows:
wmic OS get TotalVisibleMemorySize,FreePhysicalMemory
```

Python が 3.10 未満の場合、アップグレードしてください:
- **macOS**: `brew install python@3.13`
- **Linux**: `sudo apt-get install python3.13`
- **Windows**: [python.org](https://www.python.org) からダウンロード

### Claude Code

Claude Code をインストール:

```bash
# Node.js + npm でインストール
npm install -g @anthropic-ai/claude

# または公式ドキュメントを参照:
# https://docs.anthropic.com/en/docs/claude-code
```

### API キー

AnthropicAPI キーを設定:

```bash
# macOS/Linux
export ANTHROPIC_API_KEY='sk-ant-...'

# Windows (PowerShell)
$env:ANTHROPIC_API_KEY='sk-ant-...'

# 恒久的に設定する場合は ~/.bashrc や ~/.zshrc に追加:
echo "export ANTHROPIC_API_KEY='sk-ant-...'" >> ~/.zshrc
```

## 自動インストール

最も簡単な方法:

```bash
# 1. このリポジトリをクローン
git clone https://github.com/kq1kq1/headroom-setup.git
cd headroom-setup

# 2. セットアップスクリプト実行
bash setup.sh

# 3. プロンプトに従う
```

スクリプトは以下を実行します:
1. Python バージョン確認
2. 仮想環境を作成（オプション）
3. Headroom をプロキシサポート付きでインストール
4. インストール確認
5. 次のステップを表示

## 手動インストール

スクリプトを使わずインストールしたい場合:

### ステップ 1: pip パッケージをインストール

```bash
# 軽量版（8GB RAM 向け - 推奨）
pip install "headroom-ai[proxy]"

# または全機能版
pip install "headroom-ai[all]"
```

### ステップ 2: インストール確認

```bash
# Headroom がインストールされたか確認
headroom --version

# 利用可能なコマンド表示
headroom --help
```

### ステップ 3: Claude Code でテスト

```bash
# Claude Code を Headroom 経由で起動
headroom wrap claude
```

以下が実行されます:
1. Headroom プロキシ起動（ポート 8787）
2. ANTHROPIC_BASE_URL をプロキシ経由に設定
3. Claude Code を起動
4. すべての API 呼び出しの圧縮開始

## 恒久的なセットアップ（推奨）

セッション間で Headroom を保持:

```bash
# Headroom をサービス/フック としてインストール
headroom init claude

# 以降、Claude Code は自動的に Headroom を使用
claude
```

## インストール確認

インストール後、すべてが正常に動作しているか確認:

```bash
# Headroom がコマンドとして実行可能か確認
which headroom

# プロキシが起動可能か確認
headroom proxy --port 8787
# 表示: "Proxy listening on http://localhost:8787"
```

## 初回実行

```bash
# 1. Headroom + Claude Code 起動
headroom wrap claude

# 2. Claude Code でシンプルな質問:
#    「現在のディレクトリのファイルを列挙してください」

# 3. トークン削減状況をチェック
#    Headroom の出力でトークン削減率を確認
```

## アンインストール（必要な場合）

```bash
# Headroom を削除
pip uninstall headroom-ai

# フック/設定を削除
headroom unwrap claude
```

## トラブルシューティング

### Python 3.10+ が見つからない

```bash
# pipx で特定のバージョンを使用
pipx install --python python3.13 "headroom-ai[proxy]"
```

### Claude Code が見つからない

```bash
# Claude Code をインストール
npm install -g @anthropic-ai/claude

# 確認
which claude
```

### API キーが設定されていない

```bash
# 一時的に設定
export ANTHROPIC_API_KEY='あなたのキー'

# または恒久的に設定
echo "export ANTHROPIC_API_KEY='あなたのキー'" >> ~/.zshrc
source ~/.zshrc
```

### ポート 8787 が既に使用中

```bash
# 別のポートを使用
headroom wrap claude --port 9999
```

その他の問題は [トラブルシューティングガイド](./docs/TROUBLESHOOTING.md) を参照。

## 次のステップ

1. [設定ガイド](./docs/CONFIGURATION.md) で詳細な設定方法を確認
2. [パフォーマンスヒント](./docs/PERFORMANCE.md) を参照
3. 高度な機能 `--memory` や `--code-graph` を試す

## ヘルプが必要な場合

- **公式ドキュメント**: https://headroom-docs.vercel.app/docs
- **GitHub Issues**: https://github.com/chopratejas/headroom/issues
- **Discord コミュニティ**: https://discord.gg/yRmaUNpsPJ
