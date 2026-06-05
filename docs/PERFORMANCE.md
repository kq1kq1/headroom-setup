# パフォーマンスチューニングガイド

マシンとワークフローに最適な Headroom 設定にカスタマイズします。

## 現在のパフォーマンス確認

### 圧縮統計を表示

```bash
# 圧縮統計表示
headroom perf

# リアルタイムで監視
headroom wrap claude -v
# 出力で確認: "Saved X tokens (Y% compression)"

# メモリ使用量確認
# macOS
top -pid $(pgrep headroom)

# Linux
ps aux | grep headroom

# Windows (PowerShell)
Get-Process headroom | Select-Object Name, WorkingSet
```

## 8GB RAM 最適化

### プロファイル: 超軽量版

8GB RAM で余裕がない場合:

```toml
[compression]
smart_crusher_threshold = 1000  # 大きなコンテンツのみ圧縮
smart_crusher_max_items = 10
cache_alignment = true
rolling_window = false           # 複雑な処理を無効
algorithms = ["smart_crusher"]   # JSON のみ、AST/ML なし

[memory]
max_model_memory = 512           # 512MB のみ
cross_session_memory = false

[performance]
track_savings = false            # オーバーヘッド削減
show_stats = false

[storage]
store_originals = false          # オリジナルを保存しない
```

**期待結果:**
- 30-50% トークン削減
- メモリ使用量 <200MB
- 高速圧縮

### プロファイル: バランス版

8GB RAM での最適なバランス:

```toml
[compression]
smart_crusher_threshold = 500
smart_crusher_max_items = 20
cache_alignment = true
rolling_window = true
algorithms = ["smart_crusher", "code_compressor"]

[memory]
max_model_memory = 1536
cross_session_memory = false

[storage]
store_originals = true
```

**期待結果:**
- 50-75% トークン削減
- メモリ使用量 300-500MB
- バランスの取れた圧縮/速度

## チューニングパラメータ

### トークン閾値

**`smart_crusher_threshold`** - 圧縮するまでの最小トークン数

```toml
# 控えめ（圧縮少ない）
smart_crusher_threshold = 2000

# バランス（デフォルト）
smart_crusher_threshold = 500

# 攻撃的（圧縮多い）
smart_crusher_threshold = 100
```

**8GB RAM への影響:**
- 高い閾値 → CPU 少ない、メモリ多い
- 低い閾値 → CPU 多い、メモリ少ない

### 最大アイテム数

**`smart_crusher_max_items`** - 圧縮後に保持するトップ N アイテム

```toml
# 少ない（圧縮多い）
smart_crusher_max_items = 10

# 多い（圧縮少ない）
smart_crusher_max_items = 50
```

**8GB RAM 推奨:** 10-20

### アルゴリズム

**`algorithms`** - 使用する圧縮器

```toml
# 軽量（高速）
algorithms = ["smart_crusher"]

# バランス（8GB 推奨）
algorithms = ["smart_crusher", "code_compressor"]

# 全機能（16GB 以上推奨）
algorithms = ["smart_crusher", "code_compressor", "kompress_base"]
```

**8GB RAM:** 最初の 2 つを推奨

### モデルメモリ

**`max_model_memory`** - ML モデルメモリ制限（MB）

```toml
# 非常に制限
max_model_memory = 256

# 制限あり（8GB RAM）
max_model_memory = 1024

# 標準（8GB RAM）
max_model_memory = 1536

# フル（16GB+ RAM）
max_model_memory = 4096
```

## パフォーマンステスト

### セットアップのベンチマーク

```bash
# 評価スイート実行
python -m headroom.evals suite --tier 1

# 結果:
# - トークン削減率 %
# - 圧縮時間
# - 精度保持
```

### 単一タスク監視

```bash
# 統計有効化
headroom wrap claude -v

# Claude に指示:
# "コードディレクトリを検索して、結果をまとめてください"

# 出力で確認:
# - 入力トークン
# - 出力トークン
# - 削減トークン
# - 圧縮率
```

## よくあるシナリオ

### シナリオ: コード検索結果（冗長）

**問題:** 100 個以上の検索結果、とても冗長

**最適化:**

```toml
[compression]
smart_crusher_threshold = 300   # 早期圧縮
smart_crusher_max_items = 15    # 少ないアイテム
algorithms = ["smart_crusher", "code_compressor"]  # AST 対応
```

**結果:** 検索結果で 80-90% 圧縮

### シナリオ: ログ分析

**問題:** 大きなログファイル、繰り返し内容

**最適化:**

```toml
[compression]
smart_crusher_threshold = 100   # すべてのログを圧縮
algorithms = ["smart_crusher"]   # JSON/テキスト圧縮
```

**結果:** ログで 70-85% 圧縮

### シナリオ: コード生成

**問題:** ファイル全体をコンテキストに、コード生成

**最適化:**

```toml
[compression]
cache_alignment = true          # KV キャッシュ最大化
rolling_window = true           # 関連コンテキスト優先
algorithms = ["smart_crusher", "code_compressor"]  # AST 対応
```

**結果:** 50-70% 圧縮、高速生成

## メモリ管理

### メモリ使用量監視

```bash
# リアルタイム監視
while true; do
  ps aux | grep headroom | grep -v grep | awk '{print $6}'
  sleep 1
done

# MB で表示
ps aux | grep headroom | grep -v grep | awk '{printf "%.0f MB\n", $6/1024}'
```

### メモリ使用量削減

```toml
# ストレージ無効
[storage]
store_originals = false

# クロスセッションメモリ無効
[memory]
cross_session_memory = false

# モデルメモリ削減
max_model_memory = 512

# シンプルアルゴリズム
[compression]
algorithms = ["smart_crusher"]
```

### ガベージコレクション強制

```bash
# プロキシ定期再起動
headroom wrap claude --port 8787
# 2 時間ごとに停止して再起動
```

## CPU 最適化

### CPU 使用量削減

```toml
[compression]
# 圧縮回数削減
smart_crusher_threshold = 2000

# 高い計算コスト除外
algorithms = ["smart_crusher"]

# コードグラフ無効
# (実行時: headroom wrap claude --no-code-graph)
```

### 非同期処理

```bash
headroom wrap claude
# 自動的に可能な場所で非同期使用
```

## ディスク容量

### ストレージ使用量確認

```bash
du -sh .headroom/storage

# または
du -sh .headroom
```

### 古いデータ削除

```bash
# ストレージクリア
rm -rf .headroom/storage
mkdir .headroom/storage

# または ストレージ無効化
# config.toml: store_originals = false
```

## ベンチマーキング

### クイックベンチマーク

```bash
# 期待される削減率表示
headroom perf
```

### 実世界テスト

1. Headroom 起動: `headroom wrap claude`
2. Claude Code を通常通り使用
3. ログ確認: `tail -f .headroom/headroom.log`
4. 圧縮統計を確認

### 設定比較

```bash
# 現在の設定保存
cp .headroom/config.toml config.orig.toml

# 軽量版試す
cp config.lite.toml .headroom/config.toml
headroom wrap claude
# テストして結果記録

# バランス版試す
cp config.balanced.toml .headroom/config.toml
headroom wrap claude
# テストして結果記録

# 最良版を採用
cp config.balanced.toml .headroom/config.toml
```

## パフォーマンストラブル解決

### 圧縮が遅い

- 閾値を上げる
- ML モデル無効化
- 最大アイテム削減

### 圧縮が強すぎ（コンテキスト喪失）

- 閾値を下げる
- 最大アイテム増加
- アルゴリズム追加

### メモリ使用多い

- モデルメモリ削減
- ストレージ無効化
- クロスセッションメモリ無効化

### 圧縮率低い

- 閾値を下げる
- ML モデル追加
- ローリングウィンドウ有効化

## 次のステップ

より詳細な設定は [設定ガイド](./CONFIGURATION.md) を参照。

高度なチューニングは [Headroom ドキュメント](https://headroom-docs.vercel.app/docs) を確認。
