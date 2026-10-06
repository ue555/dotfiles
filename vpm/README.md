# vpm dotfiles

[`ue555/vpm`](https://github.com/ue555/vpm) で管理する Vim 環境です。
設定はこのディレクトリに置き、`setup.sh` が Vim と vpm の標準パスへ
シンボリックリンクします。

## 必要なもの

- Vim 8.0 以上
- Git 2.19 以上
- Go 1.27 以上
- Node.js 18 以上と npm（Vim language server用）

Arch Linux では Vim を次のコマンドでインストールできます。

```sh
sudo pacman -S vim
```

macOS では事前に以下を実行してください。

```sh
brew install vim git go node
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
6. `vim-language-server` を `~/.local` 以下にインストール
7. Vim プラグインを `~/.vim/pack/vpm/start` にインストール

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
│   ├── plugins.vim
│   ├── eiwa.vim
│   └── eiwa/
│       ├── windows.vim
│       ├── mac.vim
│       └── linux.vim
├── vimrc
├── vpm-lock.json
└── setup.sh
```

プラグインを追加・削除するときは `config/vpm/plugins.json` と、必要に応じて
`vim/plugins.vim` を編集してください。

## eiwa.vim（英日翻訳）

[ue555/eiwa.vim](https://github.com/ue555/eiwa.vim) は `:Eiwa` で英文を
日本語に翻訳する対話 UI です。Go 製エージェントのビルドは `plugins.json` の
`build` が `uname -s` で分岐し、Windows（Git Bash）では `scripts/build.ps1`、
Linux と macOS では `scripts/install-agent.sh` を実行します。

接続先などの設定は OS ごとに `vim/eiwa/` 以下へ分けています。
`vim/eiwa.vim` が `has('win32')` と `has('mac')` で振り分けます。

| OS | ファイル | 既定の接続先 |
|---|---|---|
| Windows | `vim/eiwa/windows.vim` | この PC の翻訳 API（`http://127.0.0.1:8000/translate`） |
| macOS | `vim/eiwa/mac.vim` | `EIWA_API_URL`、未設定なら `127.0.0.1:8000` |
| Linux | `vim/eiwa/linux.vim` | `EIWA_API_URL`、未設定なら `127.0.0.1:8000` |

翻訳 API（`ue555-Organization/eiwa`）は NVIDIA GPU と Windows が必要なため、
macOS と Linux では Windows PC の API を利用します。環境変数で接続先を
指定するか、SSH でポートを転送してください。

```sh
export EIWA_API_URL="http://<windows-host>:8000/translate"
# または
ssh -L 8000:127.0.0.1:8000 <windows-host>
```

手元の checkout で開発する場合は、`vimrc` を読む前に runtimepath へ追加します。

```vim
set runtimepath^=~/dev/eiwa.vim
```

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

`vim-language-server`、`vim-lsp`、`asyncomplete.vim`を使用し、Vim Scriptに
次の機能を提供します。既知の問題があるため、`ue555/vim9-lsp-client`は
使用していません。

- 入力中のコード補完
- 構文診断
- 定義・参照箇所への移動
- ホバー情報
- シンボル名の変更
- Vim標準のインデントによる整形

```text
gd          定義へ移動
gr          参照箇所を表示
K           ホバー情報
[d / ]d     前後の診断へ移動
<Leader>lr  シンボル名を変更
<Leader>lf  バッファ全体のインデントを整形
Ctrl-Space  補完候補を手動表示
```

Vimファイルの診断はlanguage serverへ一本化しているため、ALEのVim用linterは
無効です。状態はVim内の次のコマンドで確認できます。

```vim
:LspStatus
:LspDocumentDiagnostics
```

> [!NOTE]
> 現行 vpm はロックファイルを記録しますが、ロックファイルから復元する
> コマンドはまだ提供していません。
