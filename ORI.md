# Ori

Ori は、エディター [Winc](https://github.com/DEEIX-AI/Winc) 0.3.1030（コミット aa7add9d）に自分用の変更を加えた派生版です。2026年12月26日に変更を始めました。DEEIX AI の公式配布物ではありません。2026年12月27日に、名前を Mado から Ori に変えました。ライセンスは Winc と同じ GPL-3.0-or-later です。

## Winc から変えたところ

- HTML ファイルの見た目を、アプリの中で表示する。Windows に入っている WebView2 を使う。WebView2 は、HTML ファイルを開くとき、またはサイドバーでマウスを乗せたときに起動する。使わなくなって20秒たつと終了する
- 動画（`.mp4`）と音声（`.mp3`、`.wav`）を、アプリの中で再生する。Windows に入っている Media Foundation を使い、表示したときに読み込む。別のファイルに移ると閉じ、再生位置だけを覚える
- 編集画面の上端に、ファイルの種類ごとに色の違う帯を出す
- 端末を開けない不具合を直した。元のソースでは、レジストリから読んだ PATH の末尾に余分な文字が残り、PowerShell を起動できないことがあった
- 自動更新の確認先を Ori の GitHub に変え、zip を展開して使う版でも、アプリが自分で新しい版に入れ替えられるようにした
- 画面を日本語で使えるようにした。訳は `crates/winc-i18n/locales/ja-JP/` にある。Winc の新しい版を取り込んで文が増えたら、ここに訳を足す。訳のない文は英語で出る
- 名前、アイコン、設定の保存先を Ori 用に分けた。Winc と同じ PC で使っても設定は混ざらない

HTML のプレビューから読み込めるのは、開いているフォルダーの中にあるファイルだけです。

## ビルドして設置する

Rust と Visual Studio Build Tools が必要です。Ori を閉じてから、PowerShell で実行します。

```powershell
.\build.ps1 -Out "$env:USERPROFILE\Apps\Ori"
& "$env:USERPROFILE\Apps\Ori\register.ps1"
```

`build.ps1` は、出力先に `data` フォルダーがあれば、中の設定を残します。`register.ps1` は、右クリックメニューに「Oriで開く」を追加します。追加したメニューは `register.ps1 -Remove` で消せます。

試すだけなら、`build.ps1` に `-Quick` を付けると早く終わります。最後の最適化を省くので、本体のファイルは大きくなります。

## 新しい版を公開する

1. `VERSION` の番号を上げる。元にした Winc の版の後ろに、Ori の番号を付ける（例：`0.3.1030.1` の次は `0.3.1030.2`）
2. `release/ori/notes.md` の先頭に、変更点を書く
3. コミットして GitHub の `main` に送る
4. `.\release.ps1` を実行する

`release.ps1` は、ビルド、署名、GitHub への公開を続けて行います。公開すると、使用中の Ori に更新が届きます。Node.js と GitHub CLI が必要です。

署名に使う秘密鍵は、公開した PC の `%USERPROFILE%\.ori\update-key.dpapi` にあります。同じ PC の同じアカウントでしか読めません。鍵をなくすと、それまでに配った Ori には更新を届けられなくなり、使う人に新しい版をダウンロードし直してもらうことになります。

## アイコンを変える

アプリのアイコンは `brand/app/`、ファイルの種類別アイコンは `brand/types/` にあります。色と形は `brand/make.py` で定義しています。種類別アイコンの見た目は、`make.py` の `STYLE` を `deep`、`paper`、`ink` のどれかにすると切り替わります。

```powershell
python brand\make.py            # SVG を書き出す
python brand\build_ico.py ori   # 使うアイコンの名前を指定して .ico に変換する
```

変換したら、もう一度ビルドします。自分で描いた SVG を使うときは、`brand/app/` に置いてその名前を指定します。

種類別アイコンがエクスプローラーに出るのは、その種類の既定のアプリを Ori にしたときです。既定のアプリは Windows の設定で変えます。
