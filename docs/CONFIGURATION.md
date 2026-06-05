# Headroom 設定ガイド

Headroom の動作をカスタマイズするための設定ファイル。

## 設定ファイルの場所

Headroom は以下の順序で設定を探します:

1. `.headroom/config.toml` (ローカルプロジェクト)
2. `~/.headroom/config.toml` (ユーザーホームディレクトリ)
3. 環境変数
4. デフォルト値

## 基本的な設定

### 例から開始

```bash
cp .headroom/config.example.toml .headroom/config.toml
```

次に `.headroom/config.toml` を編集してカスタマイズしてください。

## 設定オプション

### 圧縮設定

```toml
[compression]
# このサイズ（トークン数）以上のコンテンツを圧縮
smart_crusher_threshold = 500

# 圧縮後に保持する最大アイテム数
smart_crusher_max_items = 20

# KV キャッシュ対応を有効
cache_alignment = true

# コンテキストをローリングウィンドウで適合
rolling_window = true
```

**8GB RAM での推奨値:**
- 閾値: 500 以上
- 最大アイテム: 15-20
- ML モデル (`kompress_base`) メモリ不足時は無効化

### ストレージ（可逆圧縮）

```toml
[storage]
# 元データを保持（必要時に LLM が取得可能）
store_originals = true

# 保存先
local_storage = ".headroom/storage"
```

LLM が必要に応じて元データを取得できます。

### ログ

```toml
[logging]
level = "info"              # debug, info, warning, error
file = ".headroom/headroom.log"
```

### パフォーマンス監視

```toml
[performance]
track_savings = true        # トークン削減量を追跡
track_timing = true         # 圧縮実行時間を追跡
show_stats = true           # 統計情報を表示
```

圧縮効果を確認するのに便利です。

### メモリ管理

```toml
[memory]
max_model_memory = 2048     # ML モデル最大 2GB（8GB RAM 向け）
cross_session_memory = false # セッション間メモリ共有
```

**8GB RAM での推奨:**
- 最大メモリ: 2048 (2GB)
- クロスセッションメモリ: メモリ不足時は無効化

## 環境変数でのオーバーライド

設定ファイルを環境変数で上書き:

```bash
# 閾値を設定
export HEADROOM_SMART_CRUSHER_THRESHOLD=1000

# デバッグログを有効
export HEADROOM_LOG_LEVEL=debug

# ストレージパスを設定
export HEADROOM_STORAGE_PATH=/custom/path
```

## プロファイル

### 軽量版（8GB RAM - 推奨）

```toml
[compression]
smart_crusher_threshold = 500
smart_crusher_max_items = 15
cache_alignment = true
rolling_window = true
algorithms = ["smart_crusher", "code_compressor"]

[memory]
max_model_memory = 1536
cross_session_memory = false
```

### バランス版（16GB 以上 RAM）

```toml
[compression]
smart_crusher_threshold = 200
smart_crusher_max_items = 30
cache_alignment = true
rolling_window = true
algorithms = ["smart_crusher", "code_compressor", "kompress_base"]

[memory]
max_model_memory = 4096
cross_session_memory = true
```

### 攻撃的（高速、精度低い）

```toml
[compression]
smart_crusher_threshold = 1000
smart_crusher_max_items = 5
cache_alignment = false
rolling_window = true
algorithms = ["smart_crusher"]

[memory]
max_model_memory = 1024
```

## ランタイム設定

### コマンドラインで指定

```bash
# ポートを変更
headroom wrap claude --port 9999

# 永続メモリを有効
headroom wrap claude --memory

# コードグラフ機能を有効
headroom wrap claude --code-graph

# RTK を無効（問題がある場合）
headroom wrap claude --no-rtk
```

### 環境変数で指定

```bash
export HEADROOM_PORT=9999
export HEADROOM_MEMORY=true
export HEADROOM_CODE_GRAPH=true

headroom wrap claude
```

## トラブルシューティング設定

### 設定ロード確認

```bash
# 詳細モードで使用中の設定を表示
headroom wrap claude -v
```

### デフォルトにリセット

```bash
# 設定ファイル削除
rm .headroom/config.toml

# デフォルト使用
headroom wrap claude
```

### メモリ不足

メモリエラーが出た場合:

```toml
# モデルメモリを削減
[memory]
max_model_memory = 1024    # 2GB から 1GB に

# ML 圧縮を無効化
[compression]
algorithms = ["smart_crusher", "code_compressor"]
```

## 高度なテクニック

### 複数プロファイル

```bash
# プロファイル別設定作成
cp .headroom/config.toml .headroom/config.lite.toml
cp .headroom/config.toml .headroom/config.full.toml

# 特定プロファイル使用
export HEADROOM_CONFIG=.headroom/config.lite.toml
headroom wrap claude
```

### 圧縮監視

```bash
# ログを監視
tail -f .headroom/headroom.log

# 圧縮統計表示
headroom perf
```

## 次のステップ

- [トラブルシューティング](./TROUBLESHOOTING.md) で問題解決
- [パフォーマンス最適化](./PERFORMANCE.md) で高速化
