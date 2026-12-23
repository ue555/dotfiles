# vpm dotfiles

[`ue555/vpm`](https://github.com/ue555/vpm) で管理する Vim 環境です。
設定はこのディレクトリに置き、`setup.sh` が Vim と vpm の標準パスへ
シンボリックリンクします。

## 必要なもの

- Vim 9.2.1160 以上（`+job` と `+channel` が必要）
- Git 2.19 以上
- Go 1.27 以上

Ubuntu 24.04 の apt 版 Vim は 9.1 のため、ソースから 9.2.1160 以上を
ビルドするか、条件を満たすパッケージを使ってください。

Arch Linux では Vim を次のコマンドでインストールできます。

```sh
sudo pacman -S vim
```

macOS では事前に以下を実行してください。

```sh
brew install vim git go
xcode-select --install
```

## セットアップ

```sh
cd ~/dotfiles/vpm
./setup.sh
```

`setup.sh` は次を行います。

1. `github.com/ue555/vpm` を `~/.cache/vpm/source` に取得してビルド
2. `vpm` を `~/.local/bin/vpm` にインストール
3. `vimrc` を `~/.vimrc` へリンク
4. `config/vpm` を `~/.config/vpm` へリンク
5. `vpm-lock.json` を `~/.vim/vpm-lock.json` へリンク
6. Vim プラグインを `~/.vim/pack/vpm/start` にインストール

既存のリンク先がある場合は、同じディレクトリに
`.backup.YYYYMMDDHHMMSS` を付けて退避します。

## vpm の操作

```sh
vpmctl install
vpmctl update
vpmctl sync
vpmctl clean
vpmctl list
```

インストールや更新後は、このディレクトリの `vpm-lock.json` も Git に
コミットしてください。

## ディレクトリ構成

```text
vpm/
├── bin/vpmctl
├── config/vpm/plugins.json
├── vim/
│   ├── options.vim
│   ├── keymaps.vim
│   ├── plugin_options.vim
│   ├── plugins.vim
│   └── lean.vim
├── vimrc
├── vpm-lock.json
└── setup.sh
```

プラグインを追加・削除するときは `config/vpm/plugins.json` と、必要に応じて
`vim/plugins.vim` を編集してください。

`history-tree.nvim` は Neovim 専用のため、Vim 環境では同作者の
`history-tree.vim` を使用しています。主なキーマップは次のとおりです。

```text
<Leader>e   vpm-tree の表示・非表示
<Leader>ef  現在のファイルを vpm-tree で表示
<Leader>h   ファイルアクセス履歴
<Leader>gh  Git コミット履歴
<Leader>gH  現在のファイルの Git 履歴
<Leader>gB  Git ブランチ一覧
```

## Vim Script開発

`lsp.vim` と `vim9ls` を使用し、Vim Scriptに次の機能を提供します。
`vim9ls` は Vim 自身を言語サーバーとして起動するため、Node.js は不要です。
既知の問題があるため、`ue555/vim9-lsp-client`は使用していません。

- 入力中のコード補完
- 構文診断
- 定義・参照箇所への移動
- ホバー情報
- シンボル名の変更
- Vim標準のインデントによる整形

```text
gd          定義へ移動
gr          参照箇所を表示
K           ヘルプを表示（Vim の標準動作）
[d / ]d     前後の診断へ移動
<Leader>lr  シンボル名を変更
<Leader>lf  バッファ全体のインデントを整形
Ctrl-Space  補完候補を手動表示
```

Vimファイルの診断はlanguage serverへ一本化しているため、ALEのVim用linterは
無効です。通常の Vim では `vim9ls` の checker が動かないため、`:def` の
型エラーなどは報告されません。状態はVim内の次のコマンドで確認できます。

```vim
:LspStatus
:LspDiag
```

## Go / Rust 開発

上記の補完・定義移動・リネームのキーマップは Go と Rust でも使えます。
Go と Rust では `K` がホバー情報を表示します。
必要なコマンドを Vim から見える `PATH` に追加してください。Neovim や Mason は不要です。

| 言語 | 補完・定義移動 | ALE の静的解析 | `<Leader>lf` による整形 |
| --- | --- | --- | --- |
| Go | `gopls` | `golangci-lint` | `goimports` → `gofumpt` |
| Rust | `rust-analyzer` | `cargo clippy` | `rust-analyzer` 経由の `rustfmt` |

Go は `go.work`（なければ `go.mod`）、Rust は `Cargo.toml` を開いたファイルの
親ディレクトリから探します。Rust のツールは `rustup component add rust-analyzer clippy rustfmt rust-src`
で追加できます。ALE の Cargo 実行は `--frozen` のため、新しいプロジェクトでは
先に `cargo check` で依存関係とロックファイルを準備してください。

`<Leader>` は Space です。ALE の診断は Space → `an` / `ap` で移動できます。
保存時の自動整形は行いません。

## Lean 開発

[lean.vim](https://github.com/SamuelSchlesinger/lean.vim) が Lean 4 専用の言語サーバー接続を担当します。
`lsp.vim` には Lean を登録していません。
[elan](https://github.com/leanprover/elan) で Lean 4 を入れ、`lean` と `lake` を使える状態にしてください。
`~/.elan/bin` がある場合、Vim の起動時に `PATH` へ追加します。

`.lean` ファイルを開くと、補完、定義・参照への移動、ホバー、Infoview が使えます。
入力中の補完も有効です。`K` は Lean のホバーを表示します。

```text
gd          定義へ移動
gD          宣言へ移動
gr          参照箇所を表示
K           Lean のホバー
<Leader>lr  シンボル名を変更
<Leader>la  コードアクション
<Leader>lf  バッファを整形
Ctrl-Space  補完候補を表示
\i          Infoview の表示切替
```

`<Leader>lf` は言語サーバーの整形要求を使います。この機能は Lean 4.38 以降で利用できます。
保存時の自動整形は行いません。状態は `:LeanHealth` と `:LeanStatus` で確認できます。

> [!NOTE]
> 現行 vpm はロックファイルを記録しますが、ロックファイルから復元する
> コマンドはまだ提供していません。
