#!/bin/bash

# Headroom セットアップスクリプト
# マシンに Headroom を自動インストール・設定します

set -e

echo "════════════════════════════════════════════════════════════════════════════════════"
echo "  Headroom セットアップスクリプト"
echo "  Headroom AI 圧縮ツール自動インストール"
echo "════════════════════════════════════════════════════════════════════════════════════"
echo ""

# カラーコード
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # カラーなし

# ステップ 1: Python バージョン確認
echo "[1/5] Python バージョン確認中..."
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "  見つかった Python: $PYTHON_VERSION"

# バージョン解析
MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)

if [ "$MAJOR" -lt 3 ] || ([ "$MAJOR" -eq 3 ] && [ "$MINOR" -lt 10 ]); then
    echo -e "${RED}✗ エラー: Python 3.10 以上が必要です（見つかった: $PYTHON_VERSION）${NC}"
    echo "  Python 3.10 以上をインストール:"
    echo "    macOS: brew install python@3.13"
    echo "    Linux: sudo apt-get install python3.13"
    exit 1
fi
echo -e "${GREEN}✓ Python バージョン OK${NC}"
echo ""

# ステップ 2: Claude Code がインストールされているか確認
echo "[2/5] Claude Code 確認中..."
if ! command -v claude &> /dev/null; then
    echo -e "${YELLOW}⚠ 警告: 'claude' コマンドが見つかりません${NC}"
    echo "  Claude Code をインストール:"
    echo "    npm install -g @anthropic-ai/claude"
    echo "  または: https://docs.anthropic.com/en/docs/claude-code"
    read -p "  続行しますか? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✓ Claude Code が見つかりました${NC}"
fi
echo ""

# ステップ 3: API キー確認
echo "[3/5] Anthropic API キー確認中..."
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo -e "${YELLOW}⚠ 警告: ANTHROPIC_API_KEY が設定されていません${NC}"
    echo "  設定方法:"
    echo "    export ANTHROPIC_API_KEY='sk-ant-...'"
    echo "  または ~/.zshrc や ~/.bashrc に追加"
    read -p "  続行しますか? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✓ ANTHROPIC_API_KEY が設定されています${NC}"
fi
echo ""

# ステップ 4: Headroom インストール
echo "[4/5] Headroom をインストール中..."
echo "  使用: pip install 'headroom-ai[proxy]' (軽量版、8GB RAM 推奨)"
echo ""

if pip install "headroom-ai[proxy]" 2>&1 | grep -q "Successfully installed"; then
    echo -e "${GREEN}✓ Headroom インストール完了${NC}"
else
    echo -e "${RED}✗ インストールに問題がある可能性があります - 上記の出力を確認してください${NC}"
fi
echo ""

# ステップ 5: インストール確認
echo "[5/5] インストール確認中..."
if command -v headroom &> /dev/null; then
    HEADROOM_VERSION=$(headroom --version 2>&1 || echo "unknown")
    echo -e "${GREEN}✓ Headroom は使用準備完了です${NC}"
    echo "  バージョン: $HEADROOM_VERSION"
else
    echo -e "${RED}✗ インストール後、Headroom コマンドが見つかりません${NC}"
    exit 1
fi
echo ""

# 概要
echo "════════════════════════════════════════════════════════════════════════════════════"
echo -e "${GREEN}セットアップ完了！${NC}"
echo "════════════════════════════════════════════════════════════════════════════════════"
echo ""
echo "📋 次のステップ:"
echo ""
echo "1. セットアップ確認:"
echo "   headroom --help"
echo ""
echo "2. Headroom で Claude Code を起動:"
echo "   headroom wrap claude"
echo ""
echo "3. 恒久的なセットアップ（推奨）:"
echo "   headroom init claude"
echo ""
echo "📚 ドキュメント:"
echo "  - クイックスタート: https://github.com/kq1kq1/headroom-setup"
echo "  - 設定方法: docs/CONFIGURATION.md を参照"
echo "  - トラブルシューティング: docs/TROUBLESHOOTING.md を参照"
echo ""
echo "💡 ヒント:"
echo "  - ANTHROPIC_API_KEY を設定してください"
echo "  - Headroom は約 300-500MB メモリを使用します（8GB で OK）"
echo "  - 初回実行時は、モデルの読み込みに時間がかかります"
echo ""
