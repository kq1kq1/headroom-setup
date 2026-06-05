# Headroom セットアップ

Headroom は AI エージェント用のコンテキスト圧縮ツールです。このリポジトリには、Claude Code でクロスしてを使うためのセットアップ手順、設定ファイル、自動化スクリプトが含まれています。

## Headroom とは?

[Headroom](https://github.com/chopratejas/headroom) は **コンテキスト圧縮レイヤー** で、LLM に送信する前にトークン使用量を **60～95% 削減** します。

### 圧縮できるもの
- ツール出力
- ログ
- RAG チャンク
- ファイル内容
- 会話履歴

### 特徴
- **60-95% トークン削減** — 品質は変わらず
- **ローカルファースト** — データはマシン上に保持
- **可逆圧縮** — 元データはいつでも取得可能
- **複数エージェント対応** — Claude Code、Cursor、Aider など
- **複数の圧縮アルゴリズム** — JSON、AST、テキスト、画像

## クイックスタート

### 必要なもの
- macOS、Linux、Windows
- Python 3.10 以上
- メモリ 8GB 以上
- Claude Code がインストールされていること
- Anthropic API キー

### インストール（自動）

```bash
# このリポジトリをクローン
git clone https://github.com/kq1kq1/headroom-setup.git
cd headroom-setup

# セットアップスクリプト実行
bash setup.sh
```

手動でインストールしたい場合は [インストールガイド](./INSTALLATION.md) を参照してください。

### 使用方法

インストール後、このコマンドでクロードを起動するだけ:

```bash
headroom wrap claude
```

それだけです！Claude Code のすべての API リクエストが自動的に圧縮されます。

## 設定

`.headroom/config.toml` でデフォルト設定を変更できます。詳細は [設定ガイド](./docs/CONFIGURATION.md) を参照。

## トラブルシューティング

問題が発生した場合は [トラブルシューティングガイド](./docs/TROUBLESHOOTING.md) を参照してください。

## ディレクトリ構成

```
headroom-setup/
├── README.md                          # このファイル
├── INSTALLATION.md                    # 詳細インストールガイド
├── setup.sh                           # 自動セットアップスクリプト
├── .headroom/
│   ├── config.example.toml           # 設定ファイル例
│   └── config.toml                   # あなたの設定（セットアップ後）
└── docs/
    ├── CONFIGURATION.md              # 設定リファレンス
    ├── TROUBLESHOOTING.md            # よくある問題
    └── PERFORMANCE.md                # パフォーマンスチューニング
```

## システム要件

- **メモリ**: 最小 8GB（動作確認済み）
- **ディスク容量**: インストール約 500MB
- **ネットワーク**: API 呼び出し用に必須
- **OS**: macOS、Linux、Windows（WSL2 推奨）

## 最初のセットアップ チェックリスト

- [ ] Python 3.10 以上 がインストール済み
- [ ] Claude Code がインストール済み
- [ ] ANTHROPIC_API_KEY を設定済み
- [ ] `bash setup.sh` を実行完了
- [ ] `headroom wrap claude` で起動
- [ ] 簡単なテストを実行

## 次のステップ

1. [INSTALLATION.md](./INSTALLATION.md) で詳細なインストール手順を確認
2. [設定ガイド](./docs/CONFIGURATION.md) で詳細な設定方法を確認
3. トラブル発生時は [トラブルシューティング](./docs/TROUBLESHOOTING.md) を参照

## 参考資料

- [Headroom 公式リポジトリ](https://github.com/chopratejas/headroom)
- [Headroom ドキュメント](https://headroom-docs.vercel.app/docs)
- [Discord コミュニティ](https://discord.gg/yRmaUNpsPJ)

## ライセンス

Headroom は [Apache 2.0](https://github.com/chopratejas/headroom/blob/main/LICENSE) ライセンスです。

このセットアップリポジトリは個人用です。
