# nvpm dotfiles

`nvpm` で管理する Neovim 環境です。設定はすべてこのディレクトリに置き、
`setup.sh` が XDG の標準パスへシンボリックリンクします。

## 必要なもの

- Neovim 0.11 以上
- Git 2.19 以上
- Go 1.27 以上
- `make` と C コンパイラ（Treesitter parser のビルド用）

Node.js/npm がない場合、または WSL から Windows 側の npm を参照している場合は、
`setup.sh` が Linux/macOS 用 Node.js LTS を `~/.local/opt` にインストールします。
Treesitter parser のビルドに必要な `tree-sitter-cli` も npm から自動導入します。

macOS では事前に Homebrew などで必要なコマンドを用意してください。

```sh
brew install neovim git go
xcode-select --install
```

## セットアップ

```sh
cd ~/dotfiles/nvpm
./setup.sh
```

`setup.sh` は次を行います。

1. `github.com/ue555/nvpm` を `~/.cache/nvpm/source` に取得してビルド
2. `nvpm` を `~/.local/bin/nvpm` にインストール
3. このディレクトリの設定を `~/.config/nvim` と `~/.config/nvpm` へリンク
4. ロックファイルを `~/.local/share/nvim/nvpm-lock.json` へリンク
5. 設定済みプラグインをインストール
6. Treesitter parser をインストール
7. Mason で設定済み LSP、linter、formatterをインストール

既存のリンク先がある場合は、同じディレクトリに
`.backup.YYYYMMDDHHMMSS` を付けて退避します。

`~/.local/bin` が `PATH` に含まれていない場合は、利用中のシェル設定へ
次を追加してください。

```sh
export PATH="$HOME/.local/bin:$PATH"
```

## nvpm の操作

設定ファイルのパスを毎回指定せず、`nvpmctl` から操作できます。

```sh
nvpmctl install
nvpmctl update
nvpmctl sync
nvpmctl restore
nvpmctl check
nvpmctl list
nvpmctl stats
```

`install`、`update`、`sync` を実行すると、このディレクトリの
`nvpm-lock.json` が更新されます。変更後はロックファイルも Git に
コミットしてください。

## Go・TypeScript・Lua・Vue.js開発

各言語で補完、定義・参照への移動、診断、整形を利用できます。保存時に
formatterとlinterが自動実行され、`<Leader>lf`でも手動整形できます。

| 言語 | LSP | Linter | Formatter |
|---|---|---|---|
| Go | gopls | golangci-lint | goimports、gofumpt |
| TypeScript / TSX | typescript-language-server | eslint_d | Prettier |
| Vue (SFC) | vue-language-server + typescript-language-server | eslint_d | Prettier |
| Lua | lua-language-server | lua-language-server | lua-language-server |

主なキーマップは次のとおりです。

```text
gd          定義へ移動
gD          宣言へ移動
gr          参照箇所を表示
gi          実装へ移動
K           ホバー情報
[d / ]d     前後の診断へ移動
<Leader>lr  シンボル名を変更
<Leader>la  コードアクション
<Leader>lf  バッファを整形
Ctrl-Space  補完候補を表示
```

`eslint_d`はプロジェクトのESLint設定を使用します。TypeScriptプロジェクトに
`eslint.config.js`などの設定と必要なESLintプラグインを用意してください。
導入状況はNeovim内の`:Mason`、`:LspInfo`、`:ConformInfo`で確認できます。

### TypeScriptのバージョン差（3系〜6系）

各ツールはプロジェクトの`node_modules`を優先するため、リポジトリごとに
異なるTypeScriptバージョンをそのまま扱えます。

| ツール | 解決方法 |
|---|---|
| typescript-language-server | ワークスペースの`node_modules/typescript`を優先し、無ければMason同梱版 |
| Prettier | バッファの位置から親を辿り`node_modules/.bin/prettier`を使用 |
| eslint_d | バッファの位置から親を辿りプロジェクトルートを特定して実行 |

`eslint_d`はnvim-lint標準ではエディタのカレントディレクトリしか見ないため、
モノレポや別ディレクトリから開いたファイルでグローバル版にフォールバックします。
`lua/plugins/linting.lua`でバッファ基準のルート検出に差し替えています。

古いESLint（`.eslintrc`形式）や古いTypeScriptを使うプロジェクトでは、
`typescript`と`eslint`・`eslint_d`をプロジェクトのdevDependenciesに
入れておいてください。デコレータなどの構文差は各プロジェクトの
`tsconfig.json`で解釈されるため、Neovim側の設定変更は不要です。

### Vue.js（2系・3系）

`.vue`ファイルはhybridモードで動作します。テンプレートとスタイルを
`vue-language-server`が、スクリプトを`typescript-language-server`が
`@vue/typescript-plugin`経由で担当するため、両方が同時に起動します。

Vue 3プロジェクトはMasonが導入した最新の`vue-language-server`をそのまま使用します。
追加設定は不要です。

Vue 2系（2.7以下）は`vue-language-server` 3.1.0でサポートが終了したため、
プロジェクト側にサーバを固定してインストールします。プロジェクト直下に
`node_modules/@vue/language-server`があれば自動的にそちらが優先され、
バージョンに応じて動作モードを切り替えます。

| プロジェクトのTypeScript | インストールするサーバ | 動作 |
|---|---|---|
| 5.0以降 | `@vue/language-server@~3.0.0` | hybridモード（`vue_ls` + `ts_ls`） |
| 3.x〜4.x | `@vue/language-server@2.2.12` | フルモード（`vue_ls`単独） |

TypeScript 5.0以降の場合:

```bash
npm install -D "@vue/language-server@~3.0.0" "@vue/typescript-plugin@~3.0.0" \
  "@vue/runtime-dom" vue-template-compiler
```

TypeScript 3.x〜4.xの場合:

```bash
npm install -D "@vue/language-server@2.2.12" "@vue/typescript-plugin@2.2.12" \
  "@vue/runtime-dom" vue-template-compiler
```

2.2.12はフルモードで起動し、`.vue`の型解決をサーバ自身が行います。その際は
`ts_ls`を`.vue`から外して重複と誤診断を防ぎます（`.ts`/`.js`は従来どおり
`ts_ls`が担当）。サーバに渡すTypeScriptには新しいものを使うため、`.vue`内の
診断はビルド時（`vue-tsc`）と細部が異なる場合があります。

あわせて`tsconfig.json`にVue 2向けの指定を追加します。

```jsonc
{
  "compilerOptions": { "jsx": "preserve" },
  "vueCompilerOptions": {
    "target": 2.7
    // "target": 2   // Vue 2.6以前の場合
  },
  "include": ["src/**/*.ts", "src/**/*.vue"]
}
```

`.vue`のlintには`eslint-plugin-vue`と`vue-eslint-parser`をプロジェクトに導入し、
`eslint.config.js`で有効にしてください。

```bash
npm install -D eslint eslint-plugin-vue vue-eslint-parser
```

#### `.vue`とTypeScriptバージョンの対応（実測）

`.vue`内の型解決は`@vue/typescript-plugin`がプロジェクトのtsserver上で動くため、
古いTypeScriptでは機能しません。実際に検証した結果は次のとおりです。

| プロジェクト構成 | TS 3.9〜4.8 | TS 4.9 | TS 5.0以降 |
|---|---|---|---|
| Vue 3（Mason版サーバ） | 不可 | 利用可 | 利用可 |
| Vue 2（3.0系をピン留め） | 不可 | 一部のみ | 利用可 |
| Vue 2（2.2.12をピン留め） | 利用可 | 利用可 | 利用可 |

「不可」の場合は`.vue`が素のTypeScriptとして解釈され、補完・定義ジャンプが
効かず誤った診断が出ます。Vue 2の「一部のみ」は`<script>`内だけが動作し、
テンプレートからスクリプトへの定義ジャンプができません。古いTypeScriptの
プロジェクトでは`@vue/language-server@2.2.12`を入れてください。

条件を満たさないプロジェクトを開くと警告を表示します。`.ts`/`.js`単体の
ファイルはこの制限を受けず、古いTypeScriptでも従来どおり利用できます。

なお`vue-language-server`は`require('typescript')`でTypeScriptを解決し、
5.0未満だと起動時にクラッシュします。そのため本設定では新しいTypeScriptを
`--tsdk`で渡しています（型チェック自体はプロジェクトのTypeScriptが担当します）。

#### Bootstrap Vueの補完

[ue555/cmp-bootstrap-vue](https://github.com/ue555/cmp-bootstrap-vue)により、
`.vue`ファイルでBootstrap Vueのコンポーネントタグとpropを補完します。
`vue` filetypeでのみ有効で、他のファイルには影響しません。

プロジェクトに`bootstrap-vue`（Vue 2用）または`bootstrap-vue-next`（Vue 3用）が
インストールされていると自動的に有効になります。補完候補はパッケージ同梱の
Veturメタデータ（`dist/vetur-tags.json`、`dist/vetur-attributes.json`）から
読み込むため、これらを含むバージョンが必要です。

```vue
<template>
  <b-          <!-- コンポーネントタグを補完 -->
  <b-button    <!-- 空白を入力するとpropを補完 -->
</template>
```

補完が出ない場合は、対象パッケージが検出されているか確認してください。

```vim
:lua local u = require("cmp_bootstrap_vue.utils"); print(vim.inspect(u.detect_bootstrap_packages(u.find_project_root())))
```

## ディレクトリ構成

```text
nvpm/
├── bin/nvpmctl
├── config/
│   ├── nvpm/plugins.json
│   └── nvim/
│       ├── init.lua
│       └── lua/
│           ├── config/
│           └── plugins/
│               ├── eiwa.lua
│               └── eiwa/
│                   ├── windows.lua
│                   ├── mac.lua
│                   └── linux.lua
├── nvpm-lock.json
└── setup.sh
```

プラグインを追加・削除するときは `config/nvpm/plugins.json` と対応する
`config/nvim/lua/plugins/*.lua` を編集します。現行 nvpm の遅延ロード指定と
`config` 文字列は Neovim 内では実行されないため、プラグイン設定は Lua 側で
明示的に読み込んでいます。

## eiwa.nvim（英日翻訳）

[ue555/eiwa.nvim](https://github.com/ue555/eiwa.nvim) は `:Eiwa` で英文を
日本語に翻訳する対話 UI です。Go 製エージェントのビルドは `plugins.json` の
`build` が `uname -s` で分岐し、Windows（Git Bash）では `scripts/build.ps1`、
Linux と macOS では `scripts/install-agent.sh` を実行します。

接続先などの設定は OS ごとに `lua/plugins/eiwa/` 以下へ分けています。
`lua/plugins/eiwa.lua` が `has("win32")` と `has("mac")` で振り分けます。

| OS | ファイル | 既定の接続先 |
|---|---|---|
| Windows | `lua/plugins/eiwa/windows.lua` | この PC の翻訳 API（`http://127.0.0.1:8000/translate`） |
| macOS | `lua/plugins/eiwa/mac.lua` | `EIWA_API_URL`、未設定なら `127.0.0.1:8000` |
| Linux | `lua/plugins/eiwa/linux.lua` | `EIWA_API_URL`、未設定なら `127.0.0.1:8000` |

翻訳 API（`ue555-Organization/eiwa`）は NVIDIA GPU と Windows が必要なため、
macOS と Linux では Windows PC の API を利用します。環境変数で接続先を
指定するか、SSH でポートを転送してください。

```sh
export EIWA_API_URL="http://<windows-host>:8000/translate"
# または
ssh -L 8000:127.0.0.1:8000 <windows-host>
```
