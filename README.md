# dotfiles

個人用の `dotfiles` のレポジトリ．

## セットアップ

```bash
// change XKBOPTIONS to "ctrl:nocaps" in /etc/default/keyboard, and reboot

sudo apt install etckeeper git
ssh-keygen -t ed25519
// register to GitHub
git clone <this> .dotfiles

cd .dotfiles
sudo apt install curl
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH=$PATH;$HOME/.local/bin

uv python install
uv sync
uv run ansible-playbook ansible/playbook.yaml --ask-become-pass
```

### macOS

同じplaybookがmacOSでも動く．macOSではcommandとアプリを全て[Homebrew](https://brew.sh)で入れる．

## パッケージの追加

`package` roleをincludeして，package managerごとにパッケージ名を書く．`apt`と`snap`はLinux，`brew`と`cask`はmacOSでだけ実行されるので，呼び出し側はOSを意識しなくてよい．

```yaml
- name: install peco
  include_role:
    name: package
  vars:
    packages:
      apt: [peco]
      brew: [peco]
```

GitHub releaseからversionを固定して入れる場合は`binary`(archiveを展開して`~/.local/bin`に置く)か`deb`を使う．どちらもLinuxでだけ実行され，`<name> --version`が`version`と一致すればskipする．項目の一覧は`ansible/roles/package/defaults/main.yaml`にある．

```yaml
- name: install ghq
  include_role:
    name: package
  vars:
    packages:
      brew: [ghq]
      binary:
        - name: ghq
          version: "{{ versions.ghq.version }}"
          url: https://github.com/x-motemen/ghq/releases/download/{{ versions.ghq.version }}/ghq_linux_amd64.zip
          path: ghq_linux_amd64/ghq # archive内のcommandのpath(省略時はname)
```

CIでaptのパッケージを実際には入れずに入手可能かだけ確かめる場合は`ci_check_only: true`を付ける．caskはCIでは常に存在確認だけを行う．

```bash
// System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys で Caps Lock を Control にする

xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
ssh-keygen -t ed25519
// register to GitHub
git clone <this> .dotfiles

cd .dotfiles
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH=$PATH:$HOME/.local/bin

uv python install
uv sync
uv run ansible-playbook ansible/playbook.yaml --ask-become-pass

// login shellをfishにする
echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
chsh -s /opt/homebrew/bin/fish
```

日本語入力はmozcの代わりにGoogle日本語入力(`google-japanese-ime` cask)を入れる．

## dependency更新

`.deb`やarchiveからinstallするtoolのversionは`ansible/vars/versions.yaml`に集約している．`renovate` workflow(定期実行 + 手動dispatch)が`renovate.json5`のcustom regex managerを起動してそれを読み込み,GitHub releaseを監視してリリースがあればPRを作成する．

`RENOVATE_TOKEN` secretにPAT(`repo`と`workflow` scope)が必要．

ansibleは各commandの`--version`の出力と`ansible/vars/versions.yaml`を比較し，一致しない場合に再installする．macOSではHomebrewの最新版を入れるので，このversion固定はLinuxだけに効く．

## 日本語入力

[mozc](./docs/mozc/README.md)

### Ctrl-Spaceで日英の切り替え

英語の次にJapaneseで"Japanese (Mozc)"を選択する．

![add-mozc](./images/add-mozc.png)

"Ctrl-Space"でInput Sourceを切り替えるように変更する．

| View And Customize Shortcuts           | Typing                                 | Switch                                 |
|----------------------------------------|----------------------------------------|----------------------------------------|
| ![shortcut-1](./images/shortcut-1.png) | ![shortcut-2](./images/shortcut-2.png) | ![shortcut-3](./images/shortcut-3.png) |

## gnome-terminal

gnome-terminal上での入力だけ遅れる現象が起きる場合は https://askubuntu.com/questions/1509058/input-delay-on-terminal-ubuntu-22-04-4 に従ってmutterを更新する．

## tmux

tmuxのキーバインドは以下の通り.

- `C-z c`で**ホームディレクトリで**新しいwindowをつくる
- `C-z C-c`で **現在のディレクトリで**新しいwindowをつくる
- `C-z k`で現在のwindowを消去
- `C-z n(p)`でnext(right), previous(left)のwindowへ移動
- `C-z {0-9}`で番号のwindowに移動
- `C-z |`で**現在のディレクトリで**縦にpaneを作る
- `C-z -`で**現在のディレクトリで**横にpaneを作る
- `C-z o`, `C-z C-o`で隣のpaneに移る
- `C-z M`でsessionを名前付きで保存
- `C-z N`でsessionを名前付きで復帰(補完はできなさそう)

コピーアンドペーストは以下の手順.

1. `C-z [`で画面上をカーソルで移動するモードに入る.
2. `C-z @`で現在のカーソル位置からカーソルを動かしたところまでを選択するモードに入る.
3. `C-z {p, n, f, b}`(Emacsと同じ)で範囲を選択.
4. `Alt-w`でコピーできる.
5. `C-z C-y`でペースト.

これをシステムのクリップボードに移すために`pbcopy`コマンドを作った．マウスで範囲を選択した場合も`pbcopy`コマンドが必要．

## languages

### ROS2

colconに付属する`argcomplete`はバージョンが古いため`fish`に対応していない．

```
pip3 install --user argcomplete==2.0.0
```

すれば，aptで入ったargcompleteとconflictせずに済む．

fishについては[こちらの記事を参照](https://zenn.dev/kenji_miyake/articles/c149cc1f17e168)．

## Emacs

### パッケージ管理

以下のコマンドでパッケージとロックファイル`.emacs.d/straight/versions/default.el`が更新される．

```console
emacs --batch \
  -l ~/.emacs.d/early-init.el \
  -l ~/.emacs.d/init.el \
  --eval '(let ((failed (straight-pull-all)))
            (when failed
              (message "pull failed: %S"
                       (mapcar (lambda (r) (plist-get r :package)) failed))
              (kill-emacs 1))
            (straight-freeze-versions t))'
```

### Docker over TRAMP

`/docker:<user>@<container_name>:/workspace/foo.txt`を開く．

LSPは基本的に動くが，`Server foo exited (check corresponding stderr buffer for details). Do you want to restart it? (y or n)`が出た後にすぐに`y`を押すと`Forbidden reentrant call of tramp`が出ることが多い．

### 自分用キーバインド備忘録

#### 超基本

- `C-j`: "scratch"でコマンドを実行(たまに忘れる)
- `C-p`, `C-n`: 上下移動
- `C-f`, `C-b`: カーソルを進める/戻す
- `C-a`, `C-e`: カーソルを行の先頭/末に
- `C-h`: backspace
- `C-m`: 改行
- `C-\`: 範囲選択開始
- `C-w`: 選択範囲をカット
- `C-y`: ペースト
- `C-S-v`: システムのクリップボードからペースト
- `C-s`, `C-r`: 前方/後方検索

#### ウィンドウ移動

- `C-t`: frameを移動
- `C-x 0`: 現在のframeを閉じる
- `C-x 1`: 現在のframeだけを開き他を閉じる
- `C-x 2`: 現在のframeを水平に分割
- `C-x 3`: 現在のframeを縦に分割
- `C-x C-p`, `C-x C-n`: frameを右/左に移動
- `C-x k`, `C-x C-k`: 選択したBufferを閉じる
- `C-1`, `C-2`: タブを移動

#### よく使う

- `C-x u`: undo-tree起動
- `M-%`: query-replace起動
- `C-x g`: magit起動

#### LSP周り

- `M-+-.`: シンボル参照
- `M-+-,`: シンボル参照を一つ戻る
- `C-M-i`: 続きの補完候補を出す(GUI/CUI両方で可能)

### doom-modelineのアイコン

`M-x all-the-icons-install-fonts, nerd-icons-install-fonts`をする必要がある．

### LSP

#### C++

[cpp](./docs/cpp/README.md)

#### python

Pipfileなどで管理されたプロジェクトで補完を行うには`pyvenv`パッケージを利用する．

- https://github.com/emacs-lsp/lsp-mode/issues/1290

`M-x pyvenv-activate`でPipfileがあるフォルダーを選択し`lsp-workspace-restart`すると仮想環境にインストールされたパッケージが認識される． --> もしかするとpipenvに入った状態でemacsを立ち上げる必要もあるかも．

aptで入る`node`のversionがpyrightに対して古い場合があるので https://qiita.com/nouernet/items/d6ad4d5f4f08857644de に従って`node`のバージョン管理を行うと良い．

#### 参考

- https://solist.work/blog/posts/language-server-protocol/
