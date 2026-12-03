# ansible

## パッケージの追加

`package` roleをincludeして，package managerごとにパッケージ名を書く．`apt`と`snap`はLinux，`brew`と`cask`はmacOSでだけ実行される．

```yaml
- name: install peco
  include_role:
    name: package
  vars:
    packages:
      apt: [peco]
      brew: [peco]
```

GitHub releaseからversionを固定して入れる場合は`binary`(archiveを展開して`~/.local/bin`に置く)か`deb`を使う(Linuxのみ)．`<name> --version`が`version`と一致すればskipする．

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

## dependency更新

`.deb`やarchiveからinstallするtoolのversionは`ansible/vars/versions.yaml`に集約している．`renovate` workflow(定期実行 + 手動dispatch)が`renovate.json5`のcustom regex managerを起動してそれを読み込み，GitHub releaseを監視してリリースがあればPRを作成する．

`RENOVATE_TOKEN` secretにPAT(`repo`と`workflow` scope)が必要．

ansibleは各commandの`--version`の出力と`ansible/vars/versions.yaml`を比較し，一致しない場合に再installする．macOSではHomebrewの最新版を入れるので，このversion固定はLinuxでのみ有効．．
