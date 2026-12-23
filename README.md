# dotfiles

Vim と Neovim の設定を複数のOSで共有するためのリポジトリです。
設定ファイルをコピーせず、このリポジトリ内のファイルを標準の設定パスから
シンボリックリンクで参照します。

- `nvpm/`: Neovim 0.11以上と
  [`ue555/nvpm`](https://github.com/ue555/nvpm) の設定
- `vpm/`: Vim 9.2.1160以上と
  [`ue555/vpm`](https://github.com/ue555/vpm) の設定

## Claude / CopilotなどのAIエージェントへ

新しい環境をセットアップするときは、次の規則に従ってください。

1. 最初にOS、バージョン、CPUアーキテクチャ、使用中のシェルを確認する。
2. 既存のNixOS設定やHome Manager設定がある場合は、新しい設定で上書きせず、
   既存の構成へ必要なパッケージだけを追加する。
3. Neovimは必ず0.11以上、Goは必ず1.27以上を使用する。
4. `setup.sh` を実行する前に、このREADMEのOS別手順を完了する。
5. 既存のVim/Neovim設定を手動で削除しない。`setup.sh` が既存ファイルを
   `*.backup.YYYYMMDDHHMMSS` へ退避する。
6. セットアップ後に「動作確認」の全項目を確認し、エラーを残したまま
   完了扱いにしない。
7. ロックファイルや設定ファイルを勝手に更新しない。プラグイン更新を依頼された
   場合に限り `nvpmctl update` または `vpmctl update` を実行する。

リポジトリがまだない場合は、次の固定パスへ取得します。

```sh
git clone https://github.com/ue555/dotfiles.git "$HOME/dotfiles"
```

すでに存在する場合は再クローンせず、作業ツリーを確認してから利用してください。

## 共通の必要条件

| ソフトウェア | 条件・用途 |
|---|---|
| Neovim | 0.11以上 |
| Vim | 9.2.1160以上。`lsp.vim` と `vim9ls` に使用 |
| Git | 2.19以上 |
| Go | 1.27以上。`nvpm`、`vpm`、Vimプラグインのビルドに使用 |
| Node.js / npm | Masonの一部LSP、linter、formatterとTree-sitter CLIに使用 |
| `make`、Cコンパイラ | Tree-sitter parserのビルドに使用 |
| `tree-sitter` CLI | Tree-sitter parserのビルドに使用 |
| ripgrep、fd | Telescopeによる検索に使用 |
| elan / Lean 4 | Lean の補完、定義移動、Infoview に使用。整形は Lean 4.38 以降 |

`~/.local/bin` をシェルの `PATH` に追加します。zshなら `~/.zshrc`、
bashなら `~/.bashrc` など、現在使用しているシェルの設定へ追加してください。

```sh
export PATH="$HOME/.local/bin:$PATH"
```

### setup.shの固定パスに関する注意

`nvpm/setup.sh` はセットアップ中のNeovimを
`~/.local/bin/nvim` から実行します。OSのパッケージとしてインストールした
Neovimを参照させるため、全OSでセットアップ前に次を実行します。

```sh
mkdir -p "$HOME/.local/bin"
ln -sfn "$(command -v nvim)" "$HOME/.local/bin/nvim"
```

## macOS

Homebrewを使用します。未導入の場合は
[Homebrew公式手順](https://brew.sh/)でインストールし、表示される
`brew shellenv` の設定も現在のシェルへ反映してください。

```sh
xcode-select --install
brew install neovim vim git go node tree-sitter make ripgrep fd
```

バージョンと固定パスを確認してから共通セットアップへ進みます。

```sh
nvim --version | head -n 1
vim --version | head -n 1
go version

mkdir -p "$HOME/.local/bin"
ln -sfn "$(command -v nvim)" "$HOME/.local/bin/nvim"
```

## Arch Linux

```sh
sudo pacman -Syu --needed \
  neovim vim git go nodejs npm tree-sitter-cli base-devel ripgrep fd
```

GUI環境でOSのクリップボードを使用する場合は、セッションに合わせて
どちらかを追加します。

```sh
# Wayland
sudo pacman -S --needed wl-clipboard

# X11
sudo pacman -S --needed xclip
```

```sh
mkdir -p "$HOME/.local/bin"
ln -sfn "$(command -v nvim)" "$HOME/.local/bin/nvim"
```

## NixOS

NixOSでは、既存の `/etc/nixos/configuration.nix`、flake、Home Managerの
どれでパッケージを管理しているかを先に確認してください。次は
`configuration.nix` へ追加する場合の例です。既存の属性と重複させず、
リストへマージしてください。

```nix
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    neovim
    vim
    git
    go
    nodejs
    tree-sitter
    gcc
    gnumake
    ripgrep
    fd
  ];

  # Masonが取得する一般的なLinuxバイナリを実行するために必要。
  programs.nix-ld.enable = true;

  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
```

既存構成で使用している方式に合わせて反映します。

```sh
# 通常のconfiguration.nix
sudo nixos-rebuild switch

# flakeを使用している場合の例。実際のflakeパスと構成名を使用すること
sudo nixos-rebuild switch --flake /path/to/flake#hostname

# Home Managerでユーザーパッケージを追加した場合
home-manager switch
```

NixOSで `nvpm/setup.sh` にNode.jsを直接ダウンロードさせないでください。
先にNixパッケージの `nodejs` と `tree-sitter` が利用できることを確認します。

```sh
command -v npm
command -v tree-sitter

mkdir -p "$HOME/.local/bin"
ln -sfn "$(command -v nvim)" "$HOME/.local/bin/nvim"
```

Masonのバイナリが動的リンカーのエラーで起動しない場合は、
`programs.nix-ld.enable = true` が反映されているか確認してから再ログインまたは
再起動してください。

## Rocky Linux

Rocky Linuxのバージョンを先に確認します。

```sh
cat /etc/rocky-release
uname -m
```

Rocky Linux 8/9のEPEL版Neovimは0.11未満の場合があるため、インストール前に
候補バージョンを確認します。Vim も 9.2.1160 未満の場合があるため、
`vim --version` で確認し、足りなければソースからビルドしてください。

```sh
sudo dnf install -y epel-release
dnf --showduplicates list neovim
```

0.11以上が提供されない場合は、Neovim公式リリースのtarballを使用します。
次の手順はx86_64とARM64を自動判定します。

```sh
sudo dnf install -y \
  vim-enhanced git golang gcc gcc-c++ make curl tar gzip \
  nodejs npm ripgrep fd-find

cd /tmp
case "$(uname -m)" in
  x86_64) NVIM_ARCH=x86_64 ;;
  aarch64|arm64) NVIM_ARCH=arm64 ;;
  *) printf 'Unsupported architecture: %s\n' "$(uname -m)" >&2; exit 1 ;;
esac
curl -fLO \
  "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"
sudo tar -C /opt -xzf "nvim-linux-${NVIM_ARCH}.tar.gz"
sudo ln -sfn "/opt/nvim-linux-${NVIM_ARCH}/bin/nvim" /usr/local/bin/nvim
```

Rocky LinuxでTree-sitter CLIがパッケージとして見つからない場合は、
ユーザーの `~/.local` 以下へインストールします。システム領域へ
`npm install --global` しないでください。

```sh
npm config set prefix "$HOME/.local"
npm install --global tree-sitter-cli
```

Goが1.27未満の場合は、そのままセットアップを続行せず、
[Go公式手順](https://go.dev/doc/install)で1.27以上へ更新してください。

```sh
mkdir -p "$HOME/.local/bin"
ln -sfn "$(command -v nvim)" "$HOME/.local/bin/nvim"
```

## 共通セットアップ

Neovim、Vimの順にセットアップします。

```sh
export PATH="$HOME/.local/bin:$PATH"

cd "$HOME/dotfiles/nvpm"
./setup.sh

cd "$HOME/dotfiles/vpm"
./setup.sh
```

スクリプトは次のリンクを作成します。

| リンク | このリポジトリ内の参照先 |
|---|---|
| `~/.config/nvim` | `nvpm/config/nvim` |
| `~/.config/nvpm` | `nvpm/config/nvpm` |
| `~/.local/share/nvim/nvpm-lock.json` | `nvpm/nvpm-lock.json` |
| `~/.vimrc` | `vpm/vimrc` |
| `~/.config/vpm` | `vpm/config/vpm` |
| `~/.vim/vpm-lock.json` | `vpm/vpm-lock.json` |
| `~/.local/bin/nvpmctl` | `nvpm/bin/nvpmctl` |
| `~/.local/bin/vpmctl` | `vpm/bin/vpmctl` |

## 動作確認

次のコマンドがすべて成功することを確認します。

```sh
test "$(readlink "$HOME/.config/nvim")" = \
  "$HOME/dotfiles/nvpm/config/nvim"
test "$(readlink "$HOME/.vimrc")" = \
  "$HOME/dotfiles/vpm/vimrc"

nvim --version | head -n 1
vim --version | head -n 1
go version
tree-sitter --version

nvpmctl check
nvim --headless "+checkhealth" "+qa"
vim -Nu "$HOME/.vimrc" -es "+qa"
```

GUI環境ではNeovimを開き、クリップボード、Telescope、nvpm-tree、LSPも
確認してください。

```vim
:checkhealth
:Mason
```

## 更新

設定を取得するだけなら、ロックファイルを変更しない次の操作を使用します。

```sh
git -C "$HOME/dotfiles" pull --ff-only
nvpmctl restore
```

プラグインを意図的に更新する場合だけ、次を実行して変更されたロックファイルも
Gitで管理します。

```sh
nvpmctl update
vpmctl update
git -C "$HOME/dotfiles" status --short
```

個別の構成と管理コマンドについては、[nvpm/README.md](nvpm/README.md) と
[vpm/README.md](vpm/README.md) を参照してください。
